import 'dart:async';
import 'dart:io';

import 'package:scandaglio_data/src/sync/cloud_auth_gateway.dart';
import 'package:scandaglio_data/src/sync/remote_sync_gateway.dart';
import 'package:scandaglio_data/src/sync/sync_config.dart';
import 'package:scandaglio_data/src/sync/sync_models.dart';
import 'package:supabase/supabase.dart';

/// Pure-Dart Supabase adapter implementing both [CloudAuthGateway] and
/// [RemoteSyncGateway] without Flutter/native plugin dependencies (ADR 0002).
final class SupabaseSyncClient implements CloudAuthGateway, RemoteSyncGateway {
  SupabaseSyncClient({
    required SyncConfig config,
    required AuthSessionStore sessionStore,
    SupabaseClient? client,
  }) : _config = config,
       _sessionStore = sessionStore,
       _client =
           client ??
           SupabaseClient(
             config.url,
             config.publishableKey,
             authOptions: const AuthClientOptions(
               authFlowType: AuthFlowType.implicit,
             ),
           ) {
    _authSub = _client.auth.onAuthStateChange.listen(
      _onAuthEvent,
      // GoTrue emits network/offline refresh failures as stream errors;
      // swallow them here so offline launches never throw unhandled exceptions.
      onError: (Object _) {},
    );
  }

  final SyncConfig _config;
  final SupabaseClient _client;
  final AuthSessionStore _sessionStore;
  final _userController = StreamController<CloudUser?>.broadcast();
  StreamSubscription<AuthState>? _authSub;
  CloudUser? _cachedUser;
  String? _cachedAccessToken;
  bool _disposed = false;

  @override
  CloudUser? get currentUser {
    final live = _client.auth.currentUser;
    if (live != null) {
      return CloudUser(id: live.id, email: live.email ?? '');
    }
    return _cachedUser;
  }

  @override
  String? get currentAccessToken =>
      _client.auth.currentSession?.accessToken ?? _cachedAccessToken;

  @override
  Stream<CloudUser?> get authStateChanges => _userController.stream;

  @override
  Future<void> restoreSession() async {
    final stored = await _sessionStore.load();
    if (stored == null) return;

    // Immediately expose cached user so the UI knows an account is linked
    // even if the device boots completely offline.
    _cachedUser = stored.user;
    _cachedAccessToken = stored.accessToken;
    _emitUser(_cachedUser);

    try {
      final response = await _client.auth.setSession(
        stored.refreshToken,
        accessToken: stored.accessToken,
      );
      final session = response.session;
      if (session != null) {
        await _persistSession(session);
      }
    } on AuthRetryableFetchException {
      // Offline / transient network failure — keep cached session intact.
    } on SocketException {
      // Offline — keep cached session intact.
    } on AuthException {
      // Refresh token revoked or permanently invalid — require fresh sign-in.
      _cachedUser = null;
      await _sessionStore.clear();
      _emitUser(null);
    } on Object {
      // Transient unexpected transport error — preserve cached session.
    }
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final session = response.session;
      if (session == null) {
        return const AuthFailure(AuthFailureCode.invalidCredentials);
      }
      await _persistSession(session);
      return AuthSignedIn(
        CloudUser(id: session.user.id, email: session.user.email ?? email),
      );
    } on AuthRetryableFetchException catch (e) {
      return AuthFailure(AuthFailureCode.network, e.message);
    } on SocketException catch (e) {
      return AuthFailure(AuthFailureCode.network, e.message);
    } on AuthException catch (e) {
      return AuthFailure(_mapAuthException(e), e.message);
    } on Object catch (e) {
      if (_isNetworkError(e)) {
        return AuthFailure(AuthFailureCode.network, e.toString());
      }
      return AuthFailure(AuthFailureCode.unknown, e.toString());
    }
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    try {
      final response = await _client.auth.signUp(
        email: trimmedEmail,
        password: password,
        emailRedirectTo: _config.emailRedirectUrl,
      );
      final session = response.session;
      if (session != null) {
        await _persistSession(session);
        return AuthSignedIn(
          CloudUser(
            id: session.user.id,
            email: session.user.email ?? trimmedEmail,
          ),
        );
      }
      // Supabase returns user with empty identities when email already exists
      // and email confirmations are enabled.
      final identities = response.user?.identities;
      if (identities != null && identities.isEmpty) {
        return const AuthFailure(AuthFailureCode.userAlreadyExists);
      }
      return AuthConfirmationRequired(trimmedEmail);
    } on AuthRetryableFetchException catch (e) {
      return AuthFailure(AuthFailureCode.network, e.message);
    } on SocketException catch (e) {
      return AuthFailure(AuthFailureCode.network, e.message);
    } on AuthException catch (e) {
      return AuthFailure(_mapAuthException(e), e.message);
    } on Object catch (e) {
      if (_isNetworkError(e)) {
        return AuthFailure(AuthFailureCode.network, e.toString());
      }
      return AuthFailure(AuthFailureCode.unknown, e.toString());
    }
  }

  @override
  Future<AuthFailureCode?> resetPasswordForEmail({
    required String email,
  }) async {
    if (!_config.isConfigured) return AuthFailureCode.notConfigured;
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) return AuthFailureCode.invalidEmail;

    try {
      await _client.auth.resetPasswordForEmail(
        trimmedEmail,
        redirectTo: _config.emailRedirectUrl,
      );
      return null;
    } on AuthRetryableFetchException {
      return AuthFailureCode.network;
    } on SocketException {
      return AuthFailureCode.network;
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } on Object catch (e) {
      if (_isNetworkError(e)) return AuthFailureCode.network;
      return AuthFailureCode.unknown;
    }
  }

  @override
  Future<AuthFailureCode?> updatePassword({
    required String newPassword,
  }) async {
    if (!_config.isConfigured) return AuthFailureCode.notConfigured;
    if (_client.auth.currentSession == null) {
      await restoreSession();
    }
    if (_client.auth.currentSession == null) {
      return AuthFailureCode.invalidCredentials;
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return null;
    } on AuthSessionMissingException {
      return AuthFailureCode.invalidCredentials;
    } on AuthRetryableFetchException {
      return AuthFailureCode.network;
    } on SocketException {
      return AuthFailureCode.network;
    } on AuthException catch (e) {
      return _mapAuthException(e);
    } on Object catch (e) {
      if (_isNetworkError(e)) return AuthFailureCode.network;
      return AuthFailureCode.unknown;
    }
  }

  @override
  Future<void> signOut() async {
    _cachedUser = null;
    _cachedAccessToken = null;
    await _sessionStore.clear();
    try {
      await _client.auth.signOut();
    } on Object {
      // Local session is already cleared even when signing out offline.
    }
    _emitUser(null);
  }

  @override
  Future<AuthFailureCode?> deleteAccount() async {
    if (!_config.isConfigured) return AuthFailureCode.notConfigured;
    final token = currentAccessToken?.trim() ?? '';
    if (token.isEmpty) return AuthFailureCode.invalidCredentials;

    final base = _config.url.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse('$base/functions/v1/delete-account');
    if (uri == null) return AuthFailureCode.notConfigured;

    const timeout = Duration(seconds: 20);
    final http = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await http.postUrl(uri).timeout(timeout);
      req.headers
        ..contentType = ContentType.json
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set('apikey', _config.publishableKey)
        ..set(HttpHeaders.authorizationHeader, 'Bearer $token');
      req.write('{}');

      final res = await req.close().timeout(timeout);
      await res.drain<void>().timeout(timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        _cachedUser = null;
        _cachedAccessToken = null;
        await _sessionStore.clear();
        try {
          await _client.auth.signOut();
        } on Object {
          // Local cache is already cleared.
        }
        _emitUser(null);
        return null;
      }
      if (res.statusCode == HttpStatus.unauthorized ||
          res.statusCode == HttpStatus.forbidden) {
        return AuthFailureCode.invalidCredentials;
      }
      return AuthFailureCode.unknown;
    } on SocketException {
      return AuthFailureCode.network;
    } on Object catch (e) {
      if (_isNetworkError(e)) return AuthFailureCode.network;
      return AuthFailureCode.unknown;
    } finally {
      http.close(force: true);
    }
  }

  @override
  Future<List<Map<String, Object?>>> listWorkspaces() => _guarded(() async {
    await _ensureLiveSession();
    final rows = await _client
        .from('workspaces')
        .select()
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);
    return _castRows(rows);
  });

  @override
  Future<void> push(SyncPayload payload) => _guarded(() async {
    if (payload.isEmpty) return;
    await _ensureLiveSession();

    // Upsert strictly in foreign-key-safe parent-before-child order.
    if (payload.workspaces.isNotEmpty) {
      await _client.from('workspaces').upsert(payload.workspaces);
    }
    if (payload.ingredients.isNotEmpty) {
      await _client.from('ingredients').upsert(payload.ingredients);
    }
    if (payload.purchases.isNotEmpty) {
      await _client.from('purchases').upsert(payload.purchases);
    }
    if (payload.purchaseLines.isNotEmpty) {
      await _client.from('purchase_lines').upsert(payload.purchaseLines);
    }
    if (payload.recipes.isNotEmpty) {
      await _client.from('recipes').upsert(payload.recipes);
    }
    if (payload.recipeLines.isNotEmpty) {
      await _client.from('recipe_lines').upsert(payload.recipeLines);
    }
  });

  @override
  Future<SyncPayload> pull({
    required String workspaceId,
    DateTime? sinceServerUpdatedAt,
  }) => _guarded(() async {
    await _ensureLiveSession();
    final cursor = sinceServerUpdatedAt?.toUtc().toIso8601String();

    Future<List<Map<String, Object?>>> fetchTable(
      String table, {
      required String filterColumn,
    }) async {
      var query = _client.from(table).select().eq(filterColumn, workspaceId);
      if (cursor != null) {
        query = query.gt('server_updated_at', cursor);
      }
      final rows = await query.order('server_updated_at', ascending: true);
      return _castRows(rows);
    }

    final results = await Future.wait([
      fetchTable('workspaces', filterColumn: 'id'),
      fetchTable('ingredients', filterColumn: 'workspace_id'),
      fetchTable('purchases', filterColumn: 'workspace_id'),
      fetchTable('purchase_lines', filterColumn: 'workspace_id'),
      fetchTable('recipes', filterColumn: 'workspace_id'),
      fetchTable('recipe_lines', filterColumn: 'workspace_id'),
    ]);

    DateTime? maxServerTs;
    for (final list in results) {
      for (final row in list) {
        final raw = row['server_updated_at'];
        if (raw is String) {
          final parsed = DateTime.parse(raw).toUtc();
          if (maxServerTs == null || parsed.isAfter(maxServerTs)) {
            maxServerTs = parsed;
          }
        }
      }
    }

    return SyncPayload(
      workspaces: results[0],
      ingredients: results[1],
      purchases: results[2],
      purchaseLines: results[3],
      recipes: results[4],
      recipeLines: results[5],
      maxServerUpdatedAt: maxServerTs,
    );
  });

  @override
  Stream<void> watchWorkspaceChanges(String workspaceId) {
    late final StreamController<void> controller;
    RealtimeChannel? channel;

    controller = StreamController<void>.broadcast(
      onListen: () {
        if (_client.auth.currentSession == null) return;
        channel = _client.channel('scandaglio-sync-$workspaceId');
        void notify(PostgresChangePayload _) {
          if (!controller.isClosed) controller.add(null);
        }

        channel!
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'workspaces',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'ingredients',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'workspace_id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'purchases',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'workspace_id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'purchase_lines',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'workspace_id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'recipes',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'workspace_id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'recipe_lines',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'workspace_id',
                value: workspaceId,
              ),
              callback: notify,
            )
            .subscribe();
      },
      onCancel: () {
        final active = channel;
        channel = null;
        if (active != null) {
          unawaited(_client.removeChannel(active));
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _authSub?.cancel();
    await _userController.close();
    await _client.dispose();
  }

  Future<void> _ensureLiveSession() async {
    if (_client.auth.currentSession != null) return;
    final stored = await _sessionStore.load();
    if (stored == null) {
      throw const RemoteSyncException(SyncFailureCode.unauthenticated);
    }
    final response = await _client.auth.setSession(
      stored.refreshToken,
      accessToken: stored.accessToken,
    );
    final session = response.session;
    if (session == null) {
      throw const RemoteSyncException(SyncFailureCode.unauthenticated);
    }
    await _persistSession(session);
  }

  Future<T> _guarded<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on RemoteSyncException {
      rethrow;
    } on SocketException catch (e) {
      throw RemoteSyncException(SyncFailureCode.offline, e.message);
    } on AuthRetryableFetchException catch (e) {
      throw RemoteSyncException(SyncFailureCode.offline, e.message);
    } on AuthException catch (e) {
      throw RemoteSyncException(SyncFailureCode.unauthenticated, e.message);
    } on PostgrestException catch (e) {
      throw RemoteSyncException(SyncFailureCode.remoteError, e.message);
    } on Object catch (e) {
      if (_isNetworkError(e)) {
        throw RemoteSyncException(SyncFailureCode.offline, e.toString());
      }
      throw RemoteSyncException(SyncFailureCode.remoteError, e.toString());
    }
  }

  void _onAuthEvent(AuthState state) {
    if (_disposed) return;
    final session = state.session;
    if (state.event == AuthChangeEvent.signedOut) {
      _cachedUser = null;
      unawaited(_sessionStore.clear());
      _emitUser(null);
      return;
    }
    if (session != null) {
      unawaited(_persistSession(session));
    }
  }

  Future<void> _persistSession(Session session) async {
    final user = CloudUser(
      id: session.user.id,
      email: session.user.email ?? '',
    );
    _cachedUser = user;
    final refreshToken = session.refreshToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _sessionStore.save(
        StoredAuthSession(
          refreshToken: refreshToken,
          accessToken: session.accessToken,
          userId: user.id,
          email: user.email,
        ),
      );
    }
    _emitUser(user);
  }

  void _emitUser(CloudUser? user) {
    if (!_disposed && !_userController.isClosed) {
      _userController.add(user);
    }
  }

  static List<Map<String, Object?>> _castRows(List<dynamic> raw) => [
    for (final item in raw)
      if (item is Map) Map<String, Object?>.from(item.cast<String, Object?>()),
  ];

  static bool _isNetworkError(Object error) {
    final typeName = error.runtimeType.toString();
    return typeName.contains('ClientException') ||
        typeName.contains('HandshakeException') ||
        typeName.contains('TimeoutException');
  }

  static AuthFailureCode _mapAuthException(AuthException e) {
    final code = (e.code ?? '').toLowerCase();
    final status = (e.statusCode ?? '').trim();
    final msg = e.message.toLowerCase();
    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        status == '429' ||
        msg.contains('rate limit') ||
        msg.contains('security purposes')) {
      return AuthFailureCode.rateLimited;
    }
    if (code == 'same_password' || msg.contains('different from the old')) {
      return AuthFailureCode.samePassword;
    }
    if (code == 'invalid_credentials' || msg.contains('invalid login')) {
      return AuthFailureCode.invalidCredentials;
    }
    if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
      return AuthFailureCode.emailNotConfirmed;
    }
    if (code == 'user_already_exists' || msg.contains('already registered')) {
      return AuthFailureCode.userAlreadyExists;
    }
    if (code == 'weak_password' || msg.contains('password')) {
      return AuthFailureCode.weakPassword;
    }
    if (code == 'validation_failed' && msg.contains('email')) {
      return AuthFailureCode.invalidEmail;
    }
    return AuthFailureCode.unknown;
  }
}
