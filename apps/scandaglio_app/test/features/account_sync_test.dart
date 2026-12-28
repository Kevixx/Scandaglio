import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/features/updates/providers.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

import '../helpers/test_app_harness.dart';

final class _FakeGateway implements CloudAuthGateway, RemoteSyncGateway {
  _FakeGateway({
    this.requireEmailConfirmation = false,
    this.cloudWorkspaces = const [],
    this.pullPayload = SyncPayload.empty,
  });

  bool requireEmailConfirmation;
  bool offline = false;
  AuthFailureCode? deleteAccountError;
  AuthFailureCode? resetPasswordError;
  AuthFailureCode? updatePasswordError;
  int deleteAccountCalls = 0;
  final List<String> resetPasswordEmails = [];
  final List<String> updatedPasswords = [];
  final List<Map<String, Object?>> cloudWorkspaces;
  final SyncPayload pullPayload;
  final List<SyncPayload> pushedPayloads = [];

  CloudUser? _user;
  final _authController = StreamController<CloudUser?>.broadcast();
  final _changesController = StreamController<void>.broadcast();

  @override
  CloudUser? get currentUser => _user;

  @override
  String? get currentAccessToken => _user == null ? null : 'fake-jwt-token';

  @override
  Stream<CloudUser?> get authStateChanges => _authController.stream;

  @override
  Future<void> restoreSession() async {}

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    if (password == 'wrong') {
      return const AuthFailure(AuthFailureCode.invalidCredentials);
    }
    _user = CloudUser(id: 'user-1', email: email);
    _authController.add(_user);
    return AuthSignedIn(_user!);
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async {
    if (requireEmailConfirmation) {
      return AuthConfirmationRequired(email);
    }
    return signIn(email: email, password: password);
  }

  @override
  Future<AuthFailureCode?> resetPasswordForEmail({
    required String email,
  }) async {
    resetPasswordEmails.add(email);
    return resetPasswordError;
  }

  @override
  Future<AuthFailureCode?> updatePassword({
    required String newPassword,
  }) async {
    updatedPasswords.add(newPassword);
    return updatePasswordError;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _authController.add(null);
  }

  @override
  Future<AuthFailureCode?> deleteAccount() async {
    deleteAccountCalls++;
    if (deleteAccountError != null) return deleteAccountError;
    _user = null;
    _authController.add(null);
    return null;
  }

  @override
  Future<List<Map<String, Object?>>> listWorkspaces() async {
    if (offline) throw const RemoteSyncException(SyncFailureCode.offline);
    return cloudWorkspaces;
  }

  @override
  Future<void> push(SyncPayload payload) async {
    if (offline) throw const RemoteSyncException(SyncFailureCode.offline);
    pushedPayloads.add(payload);
  }

  @override
  Future<SyncPayload> pull({
    required String workspaceId,
    DateTime? sinceServerUpdatedAt,
  }) async {
    if (offline) throw const RemoteSyncException(SyncFailureCode.offline);
    return pullPayload;
  }

  @override
  Stream<void> watchWorkspaceChanges(String workspaceId) =>
      _changesController.stream;

  @override
  Future<void> dispose() async {
    await _authController.close();
    await _changesController.close();
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('AccountSyncCard & CloudSyncController', () {
    testWidgets(
      'signs in, syncs cloud workspace into Recipes, handles offline & logout',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = ScandaglioDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );

        const iso = '2026-12-24T10:00:00.000Z';
        final cloudWs = <String, Object?>{
          'id': 'ws-cloud-mac',
          'name': 'Trattoria Roma',
          'currency': 'EUR',
          'vat_rate': '0.1',
          'target_food_cost': '0.28',
          'default_q_factor': '0.03',
          'costing_method': 'lastPrice',
          'created_at': iso,
          'updated_at': iso,
          'deleted_at': null,
          'server_updated_at': iso,
        };
        final gateway = _FakeGateway(
          cloudWorkspaces: [cloudWs],
          pullPayload: SyncPayload(
            workspaces: [cloudWs],
            ingredients: const [
              {
                'id': 'ing-cloud-1',
                'workspace_id': 'ws-cloud-mac',
                'name': 'Truffle',
                'category': 'Produce',
                'dimension': 'mass',
                'yield_fraction': '1',
                'default_unit_cost_amount': '0.5',
                'default_unit_cost_currency': 'EUR',
                'density_g_per_ml': null,
                'grams_per_piece': null,
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            recipes: const [
              {
                'id': 'rec-cloud-1',
                'workspace_id': 'ws-cloud-mac',
                'name': 'Tajarin al Tartufo',
                'portions': '1',
                'q_factor_fraction': null,
                'target_food_cost_fraction': null,
                'menu_price_amount': '28',
                'menu_price_currency': 'EUR',
                'notes': '',
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            recipeLines: const [
              {
                'id': 'rl-cloud-1',
                'workspace_id': 'ws-cloud-mac',
                'recipe_id': 'rec-cloud-1',
                'ingredient_id': 'ing-cloud-1',
                'position': 0,
                'quantity_amount': '10',
                'quantity_unit': 'g',
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            maxServerUpdatedAt: DateTime.utc(2026, 12, 24, 10),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              syncDatabaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(
                FakeClock(DateTime.utc(2026, 12, 24, 10, 5)),
              ),
              idGeneratorProvider.overrideWithValue(
                SequentialIdGenerator(prefix: 'sync'),
              ),
              initialPreferencesProvider.overrideWithValue(
                const AppPreferences(locale: Locale('en')),
              ),
              initialSyncConfigProvider.overrideWithValue(
                const SyncConfig(
                  url: 'https://demo.supabase.co',
                  publishableKey: 'sb_publishable_demo',
                ),
              ),
              syncClientFactoryProvider.overrideWithValue(
                (_, _) => (auth: gateway, remote: gateway),
              ),
              releaseFeedReaderProvider.overrideWithValue(
                FakeReleaseFeedReader(),
              ),
            ],
            child: const ScandaglioApp(initialLocation: '/settings'),
          ),
        );
        await tester.pumpAndSettle();

        // Scroll Settings ListView down to Account & cloud sync.
        final settingsScrollable = find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Account & cloud sync'),
          300,
          scrollable: settingsScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('Account & cloud sync'), findsOneWidget);
        expect(find.text('Local only'), findsOneWidget);

        // Wrong password shows localized auth failure.
        await tester.scrollUntilVisible(
          find.widgetWithText(FilledButton, 'Sign in'),
          200,
          scrollable: settingsScrollable,
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'Email'),
          'chef@osteria.it',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Password'),
          'wrong',
        );
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Sign in'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
        await tester.pumpAndSettle();
        expect(find.text('Incorrect email or password.'), findsOneWidget);

        // Valid credentials sign in, adopt cloud workspace, and sync.
        await tester.enterText(
          find.widgetWithText(TextField, 'Password'),
          'secret123',
        );
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Sign in'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('Signed in as chef@osteria.it'),
          -200,
          scrollable: settingsScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Signed in as chef@osteria.it'), findsOneWidget);
        expect(find.text('Synced'), findsOneWidget);

        // Go offline and tap Sync now: shows offline notice cleanly.
        gateway.offline = true;
        await tester.ensureVisible(find.text('Sync now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sync now'));
        await tester.pumpAndSettle();
        expect(find.text('Offline'), findsOneWidget);
        expect(find.textContaining('appear to be offline'), findsOneWidget);

        // Navigate to Recipes: cloud recipe from MacBook is immediately live!
        await tester.tap(find.text('Recipes').first);
        await tester.pumpAndSettle();
        expect(find.text('Tajarin al Tartufo'), findsOneWidget);

        // Return to Settings and sign out cleanly.
        await tester.tap(find.text('Settings').first);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Sign out'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign out'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Account & cloud sync'));
        await tester.pumpAndSettle();
        expect(find.text('Local only'), findsOneWidget);

        // Unmount ProviderScope so Drift streams close before db.close().
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await db.close();
      },
    );

    testWidgets(
      'supports Italian locale, unconfigured build notice, and email '
      'confirmation',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final unconfiguredDb = ScandaglioDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(unconfiguredDb),
              syncDatabaseProvider.overrideWithValue(unconfiguredDb),
              initialPreferencesProvider.overrideWithValue(
                const AppPreferences(locale: Locale('it')),
              ),
              initialSyncConfigProvider.overrideWithValue(SyncConfig.empty),
              releaseFeedReaderProvider.overrideWithValue(
                FakeReleaseFeedReader(),
              ),
            ],
            child: const ScandaglioApp(initialLocation: '/settings'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView).last, const Offset(0, -1000));
        await tester.pumpAndSettle();

        expect(find.text('Account e sincronizzazione cloud'), findsOneWidget);
        expect(find.text('Solo locale'), findsOneWidget);
        expect(
          find.textContaining('sincronizzazione cloud non è attiva'),
          findsOneWidget,
        );
        expect(find.text('Connessione Supabase'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await unconfiguredDb.close();

        // Configured build shows clean Create account flow & confirmation box.
        final db = ScandaglioDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );
        final gateway = _FakeGateway(requireEmailConfirmation: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              syncDatabaseProvider.overrideWithValue(db),
              initialPreferencesProvider.overrideWithValue(
                const AppPreferences(locale: Locale('it')),
              ),
              initialSyncConfigProvider.overrideWithValue(
                const SyncConfig(
                  url: 'https://demo.supabase.co',
                  publishableKey: 'sb_publishable_demo',
                ),
              ),
              syncClientFactoryProvider.overrideWithValue(
                (_, _) => (auth: gateway, remote: gateway),
              ),
              releaseFeedReaderProvider.overrideWithValue(
                FakeReleaseFeedReader(),
              ),
            ],
            child: const ScandaglioApp(initialLocation: '/settings'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView).last, const Offset(0, -1000));
        await tester.pumpAndSettle();

        expect(find.text('Connessione Supabase'), findsNothing);
        await tester.ensureVisible(find.text('Crea account'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Crea account'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'Email'),
          'nuovo@osteria.it',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Password'),
          'password123',
        );
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Crea account'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Crea account'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Account creato per nuovo@osteria.it'),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await db.close();
      },
    );

    testWidgets(
      'resets local database and permanently deletes cloud account with email '
      'confirmation guard (US-806)',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = ScandaglioDatabase(
          DatabaseConnection(
            NativeDatabase.memory(),
            closeStreamsSynchronously: true,
          ),
        );

        const iso = '2026-12-24T10:00:00.000Z';
        final cloudWs = <String, Object?>{
          'id': 'ws-cloud-del',
          'name': 'Trattoria Delete Test',
          'currency': 'EUR',
          'vat_rate': '0.1',
          'target_food_cost': '0.28',
          'default_q_factor': '0.03',
          'costing_method': 'lastPrice',
          'created_at': iso,
          'updated_at': iso,
          'deleted_at': null,
          'server_updated_at': iso,
        };
        final gateway = _FakeGateway(
          cloudWorkspaces: [cloudWs],
          pullPayload: SyncPayload(
            workspaces: [cloudWs],
            ingredients: const [
              {
                'id': 'ing-del-1',
                'workspace_id': 'ws-cloud-del',
                'name': 'Saffron',
                'category': 'Spices',
                'dimension': 'mass',
                'yield_fraction': '1',
                'default_unit_cost_amount': '5',
                'default_unit_cost_currency': 'EUR',
                'density_g_per_ml': null,
                'grams_per_piece': null,
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            recipes: const [
              {
                'id': 'rec-del-1',
                'workspace_id': 'ws-cloud-del',
                'name': 'Risotto alla Milanese',
                'portions': '1',
                'q_factor_fraction': null,
                'target_food_cost_fraction': null,
                'menu_price_amount': '18',
                'menu_price_currency': 'EUR',
                'notes': '',
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            recipeLines: const [
              {
                'id': 'rl-del-1',
                'workspace_id': 'ws-cloud-del',
                'recipe_id': 'rec-del-1',
                'ingredient_id': 'ing-del-1',
                'position': 0,
                'quantity_amount': '1',
                'quantity_unit': 'g',
                'created_at': iso,
                'updated_at': iso,
                'deleted_at': null,
                'server_updated_at': iso,
              },
            ],
            maxServerUpdatedAt: DateTime.utc(2026, 12, 24, 10),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              syncDatabaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(
                FakeClock(DateTime.utc(2026, 12, 25, 18)),
              ),
              idGeneratorProvider.overrideWithValue(
                SequentialIdGenerator(prefix: 'del'),
              ),
              initialPreferencesProvider.overrideWithValue(
                const AppPreferences(locale: Locale('en')),
              ),
              initialSyncConfigProvider.overrideWithValue(
                const SyncConfig(
                  url: 'https://demo.supabase.co',
                  publishableKey: 'sb_publishable_demo',
                ),
              ),
              syncClientFactoryProvider.overrideWithValue(
                (_, _) => (auth: gateway, remote: gateway),
              ),
              releaseFeedReaderProvider.overrideWithValue(
                FakeReleaseFeedReader(),
              ),
            ],
            child: const ScandaglioApp(initialLocation: '/settings'),
          ),
        );
        await tester.pumpAndSettle();

        final settingsScrollable = find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first;

        // Sign in to populate local DB from cloud.
        await tester.scrollUntilVisible(
          find.widgetWithText(FilledButton, 'Sign in'),
          300,
          scrollable: settingsScrollable,
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Email'),
          'owner@trattoria.it',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Password'),
          'secret123',
        );
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'Sign in'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
        await tester.pumpAndSettle();

        // Scroll to Data & account card and test Delete account email guard.
        await tester.scrollUntilVisible(
          find.widgetWithText(OutlinedButton, 'Delete account'),
          300,
          scrollable: settingsScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(OutlinedButton, 'Delete account'));
        await tester.pumpAndSettle();

        // Confirm button disabled until exact email is typed.
        final confirmBtnFinder = find.widgetWithText(
          FilledButton,
          'Delete permanently',
        );
        expect(
          tester.widget<FilledButton>(confirmBtnFinder).onPressed,
          isNull,
        );

        await tester.enterText(
          find.widgetWithText(TextField, 'Type your email to confirm'),
          'owner@trattoria.it',
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<FilledButton>(confirmBtnFinder).onPressed,
          isNotNull,
        );

        // Simulate offline error first: local data must NOT be wiped.
        gateway.deleteAccountError = AuthFailureCode.network;
        await tester.tap(confirmBtnFinder);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Cannot reach Supabase'),
          findsOneWidget,
        );

        // Now allow deletion (with Also clear local database checked).
        gateway.deleteAccountError = null;
        await tester.tap(confirmBtnFinder);
        await tester.pumpAndSettle();
        expect(gateway.deleteAccountCalls, 2);
        expect(
          find.text('Cloud account and local database deleted.'),
          findsOneWidget,
        );

        // Recipes list is now completely empty (fresh local workspace).
        await tester.tap(find.text('Recipes').first);
        await tester.pumpAndSettle();
        expect(find.text('No recipes yet'), findsOneWidget);
        expect(find.text('Risotto alla Milanese'), findsNothing);

        // Also verify standalone Reset local database works when signed out.
        await tester.tap(find.text('Settings').first);
        await tester.pumpAndSettle();
        final settingsScrollable2 = find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.widgetWithText(OutlinedButton, 'Reset local database'),
          300,
          scrollable: settingsScrollable2,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(OutlinedButton, 'Reset local database'),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(FilledButton, 'Reset local data'),
        );
        await tester.pumpAndSettle();
        expect(find.text('Local database cleared.'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await db.close();
      },
    );

    testWidgets(
      'supports Forgot password email reset when signed out and Change '
      'password when signed in (US-807)',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final db = ScandaglioDatabase(
          DatabaseConnection(NativeDatabase.memory()),
        );
        final gateway = _FakeGateway();
        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                databaseProvider.overrideWithValue(db),
                syncDatabaseProvider.overrideWithValue(db),
                clockProvider.overrideWithValue(
                  FakeClock(DateTime.utc(2026, 12, 28, 12)),
                ),
                idGeneratorProvider.overrideWithValue(
                  SequentialIdGenerator(prefix: 'pw'),
                ),
                initialPreferencesProvider.overrideWithValue(
                  const AppPreferences(locale: Locale('en')),
                ),
                preferencesStoreProvider.overrideWithValue(
                  InMemoryPreferencesStore(),
                ),
                releaseFeedReaderProvider.overrideWithValue(
                  FakeReleaseFeedReader(),
                ),
                initialSyncConfigProvider.overrideWithValue(
                  const SyncConfig(
                    url: 'https://demo.supabase.co',
                    publishableKey: 'sb_publishable_demo',
                  ),
                ),
                syncConfigStoreProvider.overrideWithValue(
                  InMemorySyncConfigStore(),
                ),
                authSessionStoreProvider.overrideWithValue(
                  InMemoryAuthSessionStore(),
                ),
                syncClientFactoryProvider.overrideWithValue(
                  (_, _) => (auth: gateway, remote: gateway),
                ),
              ],
              child: const ScandaglioApp(initialLocation: '/settings'),
            ),
          );
          await tester.pumpAndSettle();

          final settingsScrollable = find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Scrollable),
              )
              .first;

          await tester.scrollUntilVisible(
            find.text('Forgot password?'),
            300,
            scrollable: settingsScrollable,
          );
          await tester.pumpAndSettle();

          // Pre-fill email in login card -> dialog picks it up automatically.
          await tester.enterText(
            find.widgetWithText(TextField, 'Email'),
            'chef@osteria.it',
          );
          await tester.tap(find.text('Forgot password?'));
          await tester.pumpAndSettle();
          expect(find.text('Reset your password'), findsOneWidget);

          // Rate-limited response displays localized error inside dialog.
          gateway.resetPasswordError = AuthFailureCode.rateLimited;
          await tester.tap(find.text('Send reset link'));
          await tester.pumpAndSettle();
          expect(
            find.textContaining('wait a minute'),
            findsOneWidget,
          );

          // Successful send closes dialog and shows confirmation notice.
          gateway.resetPasswordError = null;
          await tester.tap(find.text('Send reset link'));
          await tester.pumpAndSettle();
          expect(gateway.resetPasswordEmails, [
            'chef@osteria.it',
            'chef@osteria.it',
          ]);
          expect(
            find.textContaining('password reset link is on its way'),
            findsOneWidget,
          );

          // Sign in and verify Change password dialog validations & success.
          await tester.enterText(
            find.widgetWithText(TextField, 'Password'),
            'oldpass123',
          );
          await tester.ensureVisible(
            find.widgetWithText(FilledButton, 'Sign in'),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
          await tester.pumpAndSettle();

          expect(gateway.currentUser?.email, 'chef@osteria.it');
          await tester.scrollUntilVisible(
            find.text('Change password'),
            -200,
            scrollable: settingsScrollable,
          );
          await tester.pumpAndSettle();
          expect(find.text('Signed in as chef@osteria.it'), findsOneWidget);
          await tester.tap(find.text('Change password'));
          await tester.pumpAndSettle();

          // Rejects mismatched passwords locally.
          await tester.enterText(
            find.widgetWithText(TextField, 'New password'),
            'newpass123',
          );
          await tester.enterText(
            find.widgetWithText(TextField, 'Confirm new password'),
            'different123',
          );
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.widgetWithText(FilledButton, 'Save'),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Passwords do not match.'), findsOneWidget);

          // Handles Supabase same_password rejection cleanly.
          await tester.enterText(
            find.widgetWithText(TextField, 'Confirm new password'),
            'newpass123',
          );
          gateway.updatePasswordError = AuthFailureCode.samePassword;
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.widgetWithText(FilledButton, 'Save'),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.textContaining('different from your current one'),
            findsOneWidget,
          );

          // Succeeds cleanly and shows localized snackbar.
          gateway.updatePasswordError = null;
          await tester.tap(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.widgetWithText(FilledButton, 'Save'),
            ),
          );
          await tester.pumpAndSettle();
          expect(gateway.updatedPasswords, ['newpass123', 'newpass123']);
          expect(find.text('Password updated.'), findsOneWidget);

          // Sign out before closing DB so Drift table watchers stop cleanly.
          await tester.tap(find.text('Sign out'));
          await tester.pumpAndSettle();
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await db.close();
        }
      },
    );
  });
}
