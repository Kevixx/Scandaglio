import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Pair of auth + remote gateways built for a given [SyncConfig].
typedef SyncClientBundle = ({
  CloudAuthGateway auth,
  RemoteSyncGateway remote,
});

/// Factory creating the cloud sync gateways. Overridden in tests with fakes.
typedef SyncClientFactory =
    SyncClientBundle Function(SyncConfig config, AuthSessionStore sessionStore);

SyncClientBundle _defaultSyncClientFactory(
  SyncConfig config,
  AuthSessionStore sessionStore,
) {
  final client = SupabaseSyncClient(config: config, sessionStore: sessionStore);
  return (auth: client, remote: client);
}

/// Optional Drift database handle used by [CloudSyncController] for delta sync
/// and local table-update observation. Remains `null` in pure in-memory widget
/// tests that do not test cloud sync.
final syncDatabaseProvider = Provider<ScandaglioDatabase?>((ref) => null);

/// Compile-time or preloaded Supabase connection configuration.
final initialSyncConfigProvider = Provider<SyncConfig>(
  (ref) => SyncConfig.fromEnvironment(),
);

final syncConfigStoreProvider = Provider<SyncConfigStore>(
  (ref) => InMemorySyncConfigStore(),
);

final authSessionStoreProvider = Provider<AuthSessionStore>(
  (ref) => InMemoryAuthSessionStore(),
);

final syncClientFactoryProvider = Provider<SyncClientFactory>(
  (ref) => _defaultSyncClientFactory,
);

final cloudSyncProvider = NotifierProvider<CloudSyncController, SyncStatus>(
  CloudSyncController.new,
);

/// Manages Supabase authentication, offline-first bidirectional Drift sync,
/// Realtime change notifications, and automatic debounced local push.
final class CloudSyncController extends Notifier<SyncStatus> {
  SyncConfig _config = SyncConfig.empty;
  CloudAuthGateway? _auth;
  SyncEngine? _engine;
  StreamSubscription<CloudUser?>? _authSub;
  StreamSubscription<void>? _realtimeSub;
  StreamSubscription<Object?>? _localChangesSub;
  Timer? _pushDebounce;
  Timer? _pullDebounce;
  String? _realtimeWorkspaceId;
  bool _initialized = false;
  bool _suppressLocalUpdates = false;

  /// Active Supabase connection config (empty when unconfigured).
  SyncConfig get activeConfig => _config;

  /// Active Supabase session access token for authenticated Edge Functions.
  String? get activeAccessToken => _auth?.currentAccessToken;

  @override
  SyncStatus build() {
    ref.onDispose(_disposeResources);
    _config = ref.watch(initialSyncConfigProvider);
    final initial = SyncStatus(isConfigured: _config.isConfigured);
    if (!_initialized) {
      _initialized = true;
      unawaited(Future<void>.microtask(_bootstrap));
    }
    return initial;
  }

  Future<void> _bootstrap() async {
    final db = ref.read(syncDatabaseProvider);
    if (db != null) {
      final saved = await db.syncDao.readState();
      if (saved != null) {
        state = state.copyWith(
          activeWorkspaceId: saved.activeWorkspaceId,
          lastSyncedAt: saved.lastSyncedAt != null
              ? DateTime.parse(saved.lastSyncedAt!).toUtc()
              : null,
        );
      }
    }

    if (!_config.isConfigured) {
      final storedCfg = await ref.read(syncConfigStoreProvider).load();
      if (storedCfg != null && storedCfg.isConfigured) {
        _config = storedCfg;
        state = state.copyWith(isConfigured: true);
      }
    }

    if (_config.isConfigured) {
      await _bindClient(_config);
      await _auth?.restoreSession();
      final user = _auth?.currentUser;
      if (user != null) {
        state = state.copyWith(user: user);
        _watchLocalChanges();
        await syncNow();
      }
    }
  }

  /// Persists and activates a runtime Supabase [config].
  Future<void> saveCustomConfig(SyncConfig config) async {
    await ref.read(syncConfigStoreProvider).save(config);
    _config = config;
    state = state.copyWith(
      isConfigured: config.isConfigured,
      clearFailure: true,
    );
    if (config.isConfigured) {
      await _bindClient(config);
      await _auth?.restoreSession();
    }
  }

  /// Signs in with [email] and [password], then immediately syncs.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    if (!_config.isConfigured) {
      return const AuthFailure(AuthFailureCode.notConfigured);
    }
    if (_auth == null) {
      await _bindClient(_config);
    }
    final result = await _auth!.signIn(email: email, password: password);
    if (result is AuthSignedIn) {
      state = state.copyWith(user: result.user, clearFailure: true);
      _watchLocalChanges();
      await syncNow();
    }
    return result;
  }

  /// Registers a new account with [email] and [password].
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async {
    if (!_config.isConfigured) {
      return const AuthFailure(AuthFailureCode.notConfigured);
    }
    if (_auth == null) {
      await _bindClient(_config);
    }
    final result = await _auth!.signUp(email: email, password: password);
    if (result is AuthSignedIn) {
      state = state.copyWith(user: result.user, clearFailure: true);
      _watchLocalChanges();
      await syncNow();
    }
    return result;
  }

  /// Sends a password-recovery email to [email].
  ///
  /// Returns `null` on success or an [AuthFailureCode] on failure.
  Future<AuthFailureCode?> resetPassword({required String email}) async {
    if (!_config.isConfigured) return AuthFailureCode.notConfigured;
    if (_auth == null) {
      await _bindClient(_config);
    }
    return _auth!.resetPasswordForEmail(email: email);
  }

  /// Updates the signed-in user's password.
  ///
  /// Returns `null` on success or an [AuthFailureCode] on failure.
  Future<AuthFailureCode?> updatePassword({required String newPassword}) async {
    if (!_config.isConfigured || _auth == null) {
      return AuthFailureCode.notConfigured;
    }
    return _auth!.updatePassword(newPassword: newPassword);
  }

  /// Signs out of the cloud account while keeping all local SQLite data intact.
  Future<void> signOut() async {
    _stopWatchers();
    await _auth?.signOut();
    await _engine?.resetLocalSyncState();
    state = SyncStatus(
      isConfigured: _config.isConfigured,
      localResetEpoch: state.localResetEpoch,
    );
  }

  /// Wipes all local SQLite data (recipes, purchases, ingredients, workspaces,
  /// sync cursors) and signs out locally so cloud sync does not immediately
  /// repopulate the wiped device. Cloud account data is untouched.
  Future<void> resetLocalDatabase() async {
    _stopWatchers();
    await _auth?.signOut();
    final db = ref.read(syncDatabaseProvider);
    if (db != null) {
      await db.syncDao.wipeAllLocalData();
    }
    state = SyncStatus(
      isConfigured: _config.isConfigured,
      localResetEpoch: state.localResetEpoch + 1,
    );
  }

  /// Permanently deletes the signed-in Supabase account (and its owned cloud
  /// workspaces) via the `delete-account` Edge Function, optionally wiping
  /// the local SQLite database as well.
  ///
  /// Returns `null` on success or an [AuthFailureCode] on failure (preserving
  /// local data untouched if cloud deletion fails).
  Future<AuthFailureCode?> deleteAccount({required bool wipeLocalData}) async {
    if (!_config.isConfigured || _auth == null) {
      return AuthFailureCode.notConfigured;
    }
    _stopWatchers();
    final failure = await _auth!.deleteAccount();
    if (failure != null) {
      if (_auth?.currentUser != null) {
        _watchLocalChanges();
      }
      return failure;
    }

    if (wipeLocalData) {
      final db = ref.read(syncDatabaseProvider);
      if (db != null) {
        await db.syncDao.wipeAllLocalData();
      }
      state = SyncStatus(
        isConfigured: _config.isConfigured,
        localResetEpoch: state.localResetEpoch + 1,
      );
    } else {
      await _engine?.resetLocalSyncState();
      state = SyncStatus(
        isConfigured: _config.isConfigured,
        localResetEpoch: state.localResetEpoch,
      );
    }
    return null;
  }

  /// Runs a bidirectional push → pull sync cycle if signed in and configured.
  Future<bool> syncNow() async {
    final engine = _engine;
    final user = _auth?.currentUser;
    if (!_config.isConfigured || engine == null || user == null) {
      return false;
    }

    state = state.copyWith(
      user: user,
      phase: SyncPhase.syncing,
      clearFailure: true,
    );

    _suppressLocalUpdates = true;
    try {
      final localWorkspaceId = await _resolveCurrentWorkspaceId();
      final outcome = await engine.syncNow(localWorkspaceId: localWorkspaceId);
      state = state.copyWith(
        user: user,
        activeWorkspaceId: outcome.workspaceId,
        phase: SyncPhase.synced,
        lastSyncedAt: outcome.syncedAt,
        clearFailure: true,
      );
      _ensureRealtime(outcome.workspaceId);
      return true;
    } on RemoteSyncException catch (e) {
      if (e.code == SyncFailureCode.offline) {
        state = state.copyWith(
          phase: SyncPhase.offline,
          failureCode: e.code,
          failureDetail: e.message,
        );
      } else {
        state = state.copyWith(
          phase: SyncPhase.error,
          failureCode: e.code,
          failureDetail: e.message,
        );
      }
      return false;
    } on Object catch (e) {
      state = state.copyWith(
        phase: SyncPhase.error,
        failureCode: SyncFailureCode.remoteError,
        failureDetail: e.toString(),
      );
      return false;
    } finally {
      // Allow any Drift tableUpdate notifications triggered by applyRemoteDelta
      // to flush on the microtask queue before re-enabling local push triggers.
      unawaited(
        Future<void>.microtask(() => _suppressLocalUpdates = false),
      );
    }
  }

  Future<String> _resolveCurrentWorkspaceId() async {
    final active = state.activeWorkspaceId;
    if (active != null) return active;
    final ws = await ref.read(ensureWorkspaceProvider)(
      defaultName: ref.read(defaultWorkspaceNameProvider),
    );
    return ws.id;
  }

  Future<void> _bindClient(SyncConfig config) async {
    _stopWatchers();
    await _authSub?.cancel();
    _authSub = null;
    await _auth?.dispose();

    final factory = ref.read(syncClientFactoryProvider);
    final sessionStore = ref.read(authSessionStoreProvider);
    final bundle = factory(config, sessionStore);
    _auth = bundle.auth;

    final db = ref.read(syncDatabaseProvider);
    _engine = db == null
        ? null
        : SyncEngine(
            syncDao: db.syncDao,
            auth: bundle.auth,
            remote: bundle.remote,
            clock: ref.read(clockProvider),
          );

    _authSub = bundle.auth.authStateChanges.listen((user) {
      if (user == null) {
        _stopWatchers();
        state = state.copyWith(clearUser: true, phase: SyncPhase.idle);
      } else {
        state = state.copyWith(user: user);
      }
    });
  }

  void _watchLocalChanges() {
    if (_localChangesSub != null) return;
    final db = ref.read(syncDatabaseProvider);
    if (db == null) return;

    final query = TableUpdateQuery.onAllTables({
      db.workspacesTable,
      db.ingredientsTable,
      db.purchasesTable,
      db.purchaseLinesTable,
      db.recipesTable,
      db.recipeLinesTable,
    });
    _localChangesSub = db.tableUpdates(query).listen((_) {
      if (_suppressLocalUpdates || _auth?.currentUser == null) return;
      _pushDebounce?.cancel();
      _pushDebounce = Timer(const Duration(milliseconds: 1200), () {
        unawaited(syncNow());
      });
    });
  }

  void _ensureRealtime(String workspaceId) {
    if (_realtimeWorkspaceId == workspaceId && _realtimeSub != null) return;
    final engine = _engine;
    if (engine == null) return;

    unawaited(_realtimeSub?.cancel());
    _realtimeWorkspaceId = workspaceId;
    _realtimeSub = engine.watchRemoteChanges(workspaceId).listen(
      (_) {
        _pullDebounce?.cancel();
        _pullDebounce = Timer(const Duration(milliseconds: 500), () {
          unawaited(syncNow());
        });
      },
      onError: (Object _) {},
    );
  }

  void _stopWatchers() {
    _pushDebounce?.cancel();
    _pushDebounce = null;
    _pullDebounce?.cancel();
    _pullDebounce = null;
    _realtimeWorkspaceId = null;
    final realtimeSub = _realtimeSub;
    _realtimeSub = null;
    if (realtimeSub != null) unawaited(realtimeSub.cancel());
    final localSub = _localChangesSub;
    _localChangesSub = null;
    if (localSub != null) unawaited(localSub.cancel());
  }

  void _disposeResources() {
    _pushDebounce?.cancel();
    _pullDebounce?.cancel();
    unawaited(_realtimeSub?.cancel());
    unawaited(_localChangesSub?.cancel());
    unawaited(_authSub?.cancel());
    final auth = _auth;
    _auth = null;
    _engine = null;
    if (auth != null) {
      unawaited(auth.dispose());
    }
  }
}
