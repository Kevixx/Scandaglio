import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

/// Lightweight loopback HTTP stub simulating Supabase GoTrue + PostgREST APIs
/// so [SupabaseSyncClient] is tested end-to-end with zero external network IO.
final class _StubSupabaseServer {
  _StubSupabaseServer._(this._server);

  final HttpServer _server;
  final List<String> recordedRequests = [];
  String? lastAuthRedirectTo;

  int? forceAuthStatus;
  Map<String, Object?>? forceAuthBody;
  int? forceRestStatus;
  int? forceDeleteAccountStatus;
  Map<String, List<Map<String, Object?>>> tableRows = {
    'workspaces': [],
    'ingredients': [],
    'purchases': [],
    'purchase_lines': [],
    'recipes': [],
    'recipe_lines': [],
  };

  String get url => 'http://127.0.0.1:${_server.port}';

  static Future<_StubSupabaseServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final stub = _StubSupabaseServer._(server);
    unawaited(stub._serve());
    return stub;
  }

  Future<void> _serve() async {
    await for (final req in _server) {
      final path = req.uri.path;
      final method = req.method;
      final bodyText = await utf8.decoder.bind(req).join();
      recordedRequests.add('$method $path');

      if (path.startsWith('/auth/v1/')) {
        await _handleAuth(req, path, bodyText);
      } else if (path.startsWith('/rest/v1/')) {
        await _handleRest(req, path, method);
      } else if (path == '/functions/v1/delete-account') {
        req.response.headers.contentType = ContentType.json;
        final status = forceDeleteAccountStatus ?? 200;
        req.response.statusCode = status;
        req.response.write(jsonEncode({'deleted': status == 200}));
        await req.response.close();
      } else {
        req.response.statusCode = 404;
        await req.response.close();
      }
    }
  }

  Future<void> _handleAuth(
    HttpRequest req,
    String path,
    String bodyText,
  ) async {
    lastAuthRedirectTo = req.uri.queryParameters['redirect_to'];
    req.response.headers.contentType = ContentType.json;
    if (forceAuthStatus != null) {
      req.response.statusCode = forceAuthStatus!;
      req.response.write(jsonEncode(forceAuthBody ?? {'msg': 'Auth error'}));
      await req.response.close();
      return;
    }

    if (path.endsWith('/logout')) {
      req.response.statusCode = 204;
      await req.response.close();
      return;
    }

    if (path.endsWith('/recover')) {
      req.response.statusCode = 200;
      req.response.write('{}');
      await req.response.close();
      return;
    }

    if (path.endsWith('/user') && req.method == 'PUT') {
      req.response.statusCode = 200;
      req.response.write(
        jsonEncode({
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'chef@osteria.it',
          'app_metadata': <String, Object?>{},
          'user_metadata': <String, Object?>{},
          'created_at': '2026-12-24T10:00:00Z',
        }),
      );
      await req.response.close();
      return;
    }

    final payload = bodyText.isEmpty
        ? const <String, Object?>{}
        : jsonDecode(bodyText) as Map<String, Object?>;
    final email = payload['email'] as String? ?? 'chef@osteria.it';

    req.response.statusCode = 200;
    req.response.write(
      jsonEncode({
        'access_token': _fakeJwt(sub: 'user-1', email: email),
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh-token-1',
        'user': {
          'id': 'user-1',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': email,
          'app_metadata': <String, Object?>{},
          'user_metadata': <String, Object?>{},
          'created_at': '2026-12-24T10:00:00Z',
        },
      }),
    );
    await req.response.close();
  }

  Future<void> _handleRest(
    HttpRequest req,
    String path,
    String method,
  ) async {
    req.response.headers.contentType = ContentType.json;
    if (forceRestStatus != null) {
      req.response.statusCode = forceRestStatus!;
      req.response.write(
        jsonEncode({
          'code': 'PGRST000',
          'message': 'Simulated PostgREST error',
        }),
      );
      await req.response.close();
      return;
    }

    final table = path.substring('/rest/v1/'.length);
    if (method == 'POST') {
      req.response.statusCode = 201;
      req.response.write('[]');
      await req.response.close();
      return;
    }

    req.response.statusCode = 200;
    req.response.write(jsonEncode(tableRows[table] ?? const []));
    await req.response.close();
  }

  Future<void> close() => _server.close(force: true);

  /// Produces a syntactically valid unsigned JWT payload with far-future exp.
  static String _fakeJwt({required String sub, required String email}) {
    String b64(Map<String, Object?> m) =>
        base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final header = b64({'alg': 'HS256', 'typ': 'JWT'});
    final exp =
        DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
        1000;
    final body = b64({
      'sub': sub,
      'email': email,
      'role': 'authenticated',
      'iat': exp - 7200,
      'exp': exp,
    });
    return '$header.$body.signature';
  }
}

void main() {
  group('SupabaseSyncClient (HTTP stub integration)', () {
    late _StubSupabaseServer server;
    late InMemoryAuthSessionStore sessionStore;
    late SupabaseSyncClient client;

    setUp(() async {
      server = await _StubSupabaseServer.start();
      sessionStore = InMemoryAuthSessionStore();
      client = SupabaseSyncClient(
        config: SyncConfig(
          url: server.url,
          publishableKey: 'sb_publishable_test_key',
        ),
        sessionStore: sessionStore,
      );
    });

    tearDown(() async {
      await client.dispose();
      await server.close();
    });

    test('signIn persists session, lists workspaces, pushes in FK order, pulls '
        'with server watermark, and signs out', () async {
      final emitted = <CloudUser?>[];
      final sub = client.authStateChanges.listen(emitted.add);
      addTearDown(sub.cancel);

      final authRes = await client.signIn(
        email: 'chef@osteria.it',
        password: 'password123',
      );
      expect(authRes, isA<AuthSignedIn>());
      expect(client.currentUser?.email, 'chef@osteria.it');
      expect((await sessionStore.load())?.refreshToken, 'refresh-token-1');

      const iso = '2026-12-24T10:00:00Z';
      const isoLater = '2026-12-24T10:05:00Z';
      server.tableRows = {
        'workspaces': [
          {'id': 'ws-1', 'name': 'Osteria', 'server_updated_at': iso},
        ],
        'ingredients': [
          {'id': 'ing-1', 'workspace_id': 'ws-1', 'server_updated_at': iso},
        ],
        'purchases': [
          {'id': 'pur-1', 'workspace_id': 'ws-1', 'server_updated_at': iso},
        ],
        'purchase_lines': [
          {'id': 'pl-1', 'workspace_id': 'ws-1', 'server_updated_at': iso},
        ],
        'recipes': [
          {
            'id': 'rec-1',
            'workspace_id': 'ws-1',
            'server_updated_at': isoLater,
          },
        ],
        'recipe_lines': [
          {'id': 'rl-1', 'workspace_id': 'ws-1', 'server_updated_at': iso},
        ],
      };

      final workspaces = await client.listWorkspaces();
      expect(workspaces, hasLength(1));
      expect(workspaces.single['id'], 'ws-1');

      server.recordedRequests.clear();
      await client.push(SyncPayload.empty);
      expect(server.recordedRequests, isEmpty);

      await client.push(
        const SyncPayload(
          workspaces: [
            {'id': 'ws-1'},
          ],
          ingredients: [
            {'id': 'ing-1'},
          ],
          purchases: [
            {'id': 'pur-1'},
          ],
          purchaseLines: [
            {'id': 'pl-1'},
          ],
          recipes: [
            {'id': 'rec-1'},
          ],
          recipeLines: [
            {'id': 'rl-1'},
          ],
        ),
      );
      expect(server.recordedRequests, [
        'POST /rest/v1/workspaces',
        'POST /rest/v1/ingredients',
        'POST /rest/v1/purchases',
        'POST /rest/v1/purchase_lines',
        'POST /rest/v1/recipes',
        'POST /rest/v1/recipe_lines',
      ]);

      final pulled = await client.pull(
        workspaceId: 'ws-1',
        sinceServerUpdatedAt: DateTime.utc(2026, 12, 24, 9),
      );
      expect(pulled.totalRowCount, 6);
      expect(pulled.maxServerUpdatedAt, DateTime.utc(2026, 12, 24, 10, 5));

      await client.signOut();
      expect(client.currentUser, isNull);
      expect(await sessionStore.load(), isNull);
      expect(emitted, contains(isNull));
    });

    test('deleteAccount invokes Edge Function, clears session on 200, and '
        'maps HTTP errors cleanly', () async {
      // Signed out -> invalidCredentials
      expect(
        await client.deleteAccount(),
        AuthFailureCode.invalidCredentials,
      );

      await client.signIn(email: 'chef@osteria.it', password: 'secret');
      expect(client.currentAccessToken, isNotNull);

      // Server error preserves session
      server.forceDeleteAccountStatus = 500;
      expect(await client.deleteAccount(), AuthFailureCode.unknown);
      expect(client.currentUser, isNotNull);

      // 401 -> invalidCredentials
      server.forceDeleteAccountStatus = 401;
      expect(await client.deleteAccount(), AuthFailureCode.invalidCredentials);

      // 200 -> deletes account & clears local session
      server.forceDeleteAccountStatus = 200;
      expect(await client.deleteAccount(), isNull);
      expect(client.currentUser, isNull);
      expect(await sessionStore.load(), isNull);
      expect(
        server.recordedRequests,
        contains('POST /functions/v1/delete-account'),
      );
    });

    test('signUp handles immediate session, email confirmation, and duplicate '
        'account responses', () async {
      // 1. Immediate session — passes hosted confirmation landing page URL.
      final direct = await client.signUp(
        email: 'new@osteria.it',
        password: 'password123',
      );
      expect(direct, isA<AuthSignedIn>());
      expect(server.lastAuthRedirectTo, SyncConfig.defaultEmailRedirectUrl);

      // 2. Email confirmation required (no session, non-empty identities)
      server
        ..forceAuthStatus = 200
        ..forceAuthBody = {
          'id': 'user-2',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'confirm@osteria.it',
          'identities': [
            {'id': 'id-1', 'user_id': 'user-2', 'provider': 'email'},
          ],
          'app_metadata': <String, Object?>{},
          'user_metadata': <String, Object?>{},
          'created_at': '2026-12-24T10:00:00Z',
        };
      final confirm = await client.signUp(
        email: 'confirm@osteria.it',
        password: 'password123',
      );
      expect(
        confirm,
        isA<AuthConfirmationRequired>().having(
          (r) => r.email,
          'email',
          'confirm@osteria.it',
        ),
      );

      // 3. Existing user with empty identities
      server.forceAuthBody = {
        'id': 'user-2',
        'aud': 'authenticated',
        'role': 'authenticated',
        'email': 'confirm@osteria.it',
        'identities': <Object?>[],
        'app_metadata': <String, Object?>{},
        'user_metadata': <String, Object?>{},
        'created_at': '2026-12-24T10:00:00Z',
      };
      final dup = await client.signUp(
        email: 'confirm@osteria.it',
        password: 'password123',
      );
      expect(
        dup,
        isA<AuthFailure>().having(
          (r) => r.code,
          'code',
          AuthFailureCode.userAlreadyExists,
        ),
      );
    });

    test('resetPasswordForEmail sends redirect_to and maps rate limits, and '
        'updatePassword updates signed-in credentials', () async {
      // 1. Blank email fails locally without network call.
      expect(
        await client.resetPasswordForEmail(email: '   '),
        AuthFailureCode.invalidEmail,
      );

      // 2. Valid recovery email posts to /auth/v1/recover with redirect_to.
      expect(
        await client.resetPasswordForEmail(email: 'chef@osteria.it'),
        isNull,
      );
      expect(server.recordedRequests, contains('POST /auth/v1/recover'));
      expect(server.lastAuthRedirectTo, SyncConfig.defaultEmailRedirectUrl);

      // 3. Rate-limited recovery maps cleanly.
      server
        ..forceAuthStatus = 429
        ..forceAuthBody = {
          'error_code': 'over_email_send_rate_limit',
          'msg': 'For security purposes, you can only request this after 60s',
        };
      expect(
        await client.resetPasswordForEmail(email: 'chef@osteria.it'),
        AuthFailureCode.rateLimited,
      );

      // 4. updatePassword requires an active session.
      server
        ..forceAuthStatus = null
        ..forceAuthBody = null;
      expect(
        await client.updatePassword(newPassword: 'new-secret-123'),
        AuthFailureCode.invalidCredentials,
      );

      // 5. Once signed in, updatePassword calls PUT /auth/v1/user.
      await client.signIn(email: 'chef@osteria.it', password: 'secret');
      expect(
        await client.updatePassword(newPassword: 'new-secret-123'),
        isNull,
      );
      expect(server.recordedRequests, contains('PUT /auth/v1/user'));

      // 6. Same-password rejection maps cleanly.
      server
        ..forceAuthStatus = 422
        ..forceAuthBody = {
          'error_code': 'same_password',
          'msg': 'New password should be different from the old password',
        };
      expect(
        await client.updatePassword(newPassword: 'new-secret-123'),
        AuthFailureCode.samePassword,
      );
    });

    test('maps Supabase Auth and PostgREST error codes cleanly', () async {
      final cases = <(String, String, AuthFailureCode)>[
        (
          'invalid_credentials',
          'Invalid login',
          AuthFailureCode.invalidCredentials,
        ),
        (
          'email_not_confirmed',
          'Email not confirmed',
          AuthFailureCode.emailNotConfirmed,
        ),
        (
          'user_already_exists',
          'Already registered',
          AuthFailureCode.userAlreadyExists,
        ),
        ('weak_password', 'Password too short', AuthFailureCode.weakPassword),
        ('validation_failed', 'Invalid email', AuthFailureCode.invalidEmail),
        ('other_code', 'Unexpected', AuthFailureCode.unknown),
      ];

      for (final (code, msg, expected) in cases) {
        server
          ..forceAuthStatus = 400
          ..forceAuthBody = {'error_code': code, 'msg': msg};
        final res = await client.signIn(
          email: 'chef@osteria.it',
          password: 'pw',
        );
        expect(
          res,
          isA<AuthFailure>().having((r) => r.code, 'code', expected),
          reason: code,
        );
      }

      // Unauthenticated pull throws SyncFailureCode.unauthenticated
      await expectLater(
        () => client.pull(workspaceId: 'ws-1'),
        throwsA(
          isA<RemoteSyncException>().having(
            (e) => e.code,
            'code',
            SyncFailureCode.unauthenticated,
          ),
        ),
      );

      // Authenticated PostgREST 500 throws SyncFailureCode.remoteError
      server.forceAuthStatus = null;
      await client.signIn(email: 'chef@osteria.it', password: 'password123');
      server.forceRestStatus = 500;
      await expectLater(
        () => client.listWorkspaces(),
        throwsA(
          isA<RemoteSyncException>().having(
            (e) => e.code,
            'code',
            SyncFailureCode.remoteError,
          ),
        ),
      );
    });

    test(
      'restoreSession refreshes stored token and clears revoked tokens',
      () async {
        await sessionStore.save(
          const StoredAuthSession(
            refreshToken: 'stored-rt',
            userId: 'user-1',
            email: 'chef@osteria.it',
          ),
        );

        await client.restoreSession();
        expect(client.currentUser?.email, 'chef@osteria.it');
        expect((await sessionStore.load())?.refreshToken, 'refresh-token-1');

        // Revoked refresh token clears session store.
        await client.signOut();
        await sessionStore.save(
          const StoredAuthSession(
            refreshToken: 'revoked-rt',
            userId: 'user-1',
            email: 'chef@osteria.it',
          ),
        );
        server
          ..forceAuthStatus = 400
          ..forceAuthBody = {
            'error_code': 'refresh_token_not_found',
            'msg': 'Invalid Refresh Token',
          };
        await client.restoreSession();
        expect(client.currentUser, isNull);
        expect(await sessionStore.load(), isNull);
      },
    );

    test(
      'preserves cached session when offline and classifies network errors',
      () async {
        await server.close();
        await sessionStore.save(
          const StoredAuthSession(
            refreshToken: 'offline-rt',
            userId: 'user-1',
            email: 'chef@osteria.it',
          ),
        );

        await client.restoreSession();
        expect(client.currentUser?.email, 'chef@osteria.it');
        expect(await sessionStore.load(), isNotNull);

        final signInRes = await client.signIn(
          email: 'chef@osteria.it',
          password: 'pw',
        );
        expect(
          signInRes,
          isA<AuthFailure>().having(
            (r) => r.code,
            'code',
            AuthFailureCode.network,
          ),
        );

        final signUpRes = await client.signUp(
          email: 'chef@osteria.it',
          password: 'pw',
        );
        expect(
          signUpRes,
          isA<AuthFailure>().having(
            (r) => r.code,
            'code',
            AuthFailureCode.network,
          ),
        );

        await expectLater(
          () => client.listWorkspaces(),
          throwsA(
            isA<RemoteSyncException>().having(
              (e) => e.code,
              'code',
              SyncFailureCode.offline,
            ),
          ),
        );
      },
    );
  });

  group('SyncConfig, SyncStatus & stores unit tests', () {
    test('covers value helpers, copyWith, and in-memory stores', () async {
      expect(SyncConfig.fromEnvironment().isConfigured, isFalse);
      expect(
        SyncConfig.resolve(
          rawEnvironment: 'prod',
          prodUrl: 'https://prod.supabase.co',
          prodKey: 'sb_publishable_prod',
          localUrl: 'http://127.0.0.1:54321',
          localKey: 'sb_publishable_local',
        ),
        const SyncConfig(
          url: 'https://prod.supabase.co',
          publishableKey: 'sb_publishable_prod',
        ),
      );
      expect(
        SyncConfig.resolve(
          rawEnvironment: 'local',
          prodUrl: 'https://prod.supabase.co',
          prodKey: 'sb_publishable_prod',
          localUrl: 'http://127.0.0.1:54321',
          localKey: 'sb_publishable_local',
        ),
        const SyncConfig(
          url: 'http://127.0.0.1:54321',
          publishableKey: 'sb_publishable_local',
          environment: SyncEnvironment.local,
        ),
      );
      final offlineCfg = SyncConfig.resolve(
        rawEnvironment: 'offline',
        prodUrl: 'https://prod.supabase.co',
        prodKey: 'sb_publishable_prod',
      );
      expect(offlineCfg.isOfflineOnly, isTrue);
      expect(offlineCfg.isConfigured, isFalse);
      expect(
        SyncConfig.parseEnvironment('test'),
        SyncEnvironment.local,
      );
      expect(
        const SyncConfig(url: 'not-a-url', publishableKey: 'k').isConfigured,
        isFalse,
      );
      expect(
        const SyncConfig(
          url: 'https://x.supabase.co',
          publishableKey: 'k',
        ).hashCode,
        const SyncConfig(
          url: 'https://x.supabase.co',
          publishableKey: 'k',
        ).hashCode,
      );

      final cfgStore = InMemorySyncConfigStore();
      const cfg = SyncConfig(url: 'https://x.supabase.co', publishableKey: 'k');
      await cfgStore.save(cfg);
      expect(await cfgStore.load(), cfg);
      await cfgStore.clear();
      expect(await cfgStore.load(), isNull);

      final authStore = InMemoryAuthSessionStore();
      const s = StoredAuthSession(
        refreshToken: 'rt',
        userId: 'u',
        email: 'a@b.c',
      );
      await authStore.save(s);
      expect(await authStore.load(), s);
      await authStore.clear();
      expect(await authStore.load(), isNull);

      const user = CloudUser(id: 'u', email: 'a@b.c');
      expect(user.hashCode, const CloudUser(id: 'u', email: 'a@b.c').hashCode);

      final status = const SyncStatus(isConfigured: true).copyWith(
        user: user,
        activeWorkspaceId: 'ws-1',
        phase: SyncPhase.synced,
        lastSyncedAt: DateTime.utc(2026),
        failureCode: SyncFailureCode.offline,
        failureDetail: 'err',
      );
      expect(status.isSignedIn, isTrue);
      final cleared = status.copyWith(
        clearUser: true,
        clearActiveWorkspaceId: true,
        clearLastSyncedAt: true,
        clearFailure: true,
      );
      expect(cleared.isSignedIn, isFalse);
      expect(cleared.activeWorkspaceId, isNull);
      expect(cleared.lastSyncedAt, isNull);
      expect(cleared.failureCode, isNull);

      expect(
        const RemoteSyncException(SyncFailureCode.offline, 'down').toString(),
        contains('offline'),
      );
    });
  });
}
