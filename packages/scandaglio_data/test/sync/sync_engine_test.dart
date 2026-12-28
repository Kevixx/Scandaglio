import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

/// In-memory fake cloud backend mimicking Postgres LWW triggers and monotonic
/// `server_updated_at` timestamps across multiple devices.
final class _FakeCloudBackend implements RemoteSyncGateway {
  final Map<String, Map<String, Object?>> workspaces = {};
  final Map<String, Map<String, Object?>> ingredients = {};
  final Map<String, Map<String, Object?>> purchases = {};
  final Map<String, Map<String, Object?>> purchaseLines = {};
  final Map<String, Map<String, Object?>> recipes = {};
  final Map<String, Map<String, Object?>> recipeLines = {};

  final _changes = StreamController<String>.broadcast();
  DateTime _serverClock = DateTime.utc(2026, 12, 24, 10);
  bool offline = false;

  DateTime _tickServerClock() =>
      _serverClock = _serverClock.add(const Duration(seconds: 1));

  @override
  Future<List<Map<String, Object?>>> listWorkspaces() async {
    _checkOnline();
    final active =
        [
          for (final ws in workspaces.values)
            if (ws['deleted_at'] == null) Map<String, Object?>.from(ws),
        ]..sort(
          (a, b) => (a['created_at']! as String).compareTo(
            b['created_at']! as String,
          ),
        );
    return active;
  }

  @override
  Future<void> push(SyncPayload payload) async {
    _checkOnline();
    _upsertAll(workspaces, payload.workspaces);
    _upsertAll(ingredients, payload.ingredients);
    _upsertAll(purchases, payload.purchases);
    _upsertAll(purchaseLines, payload.purchaseLines);
    _upsertAll(recipes, payload.recipes);
    _upsertAll(recipeLines, payload.recipeLines);
    for (final ws in workspaces.keys) {
      if (!_changes.isClosed) _changes.add(ws);
    }
  }

  @override
  Future<SyncPayload> pull({
    required String workspaceId,
    DateTime? sinceServerUpdatedAt,
  }) async {
    _checkOnline();
    final cutoff = sinceServerUpdatedAt?.toUtc();

    List<Map<String, Object?>> selectRows(
      Map<String, Map<String, Object?>> table,
      String wsField,
    ) => [
      for (final row in table.values)
        if (row[wsField] == workspaceId &&
            (cutoff == null ||
                DateTime.parse(
                  row['server_updated_at']! as String,
                ).toUtc().isAfter(cutoff)))
          Map<String, Object?>.from(row),
    ];

    final ws = selectRows(workspaces, 'id');
    final ing = selectRows(ingredients, 'workspace_id');
    final pur = selectRows(purchases, 'workspace_id');
    final pl = selectRows(purchaseLines, 'workspace_id');
    final rec = selectRows(recipes, 'workspace_id');
    final rl = selectRows(recipeLines, 'workspace_id');

    DateTime? maxTs;
    for (final list in [ws, ing, pur, pl, rec, rl]) {
      for (final r in list) {
        final ts = DateTime.parse(r['server_updated_at']! as String).toUtc();
        if (maxTs == null || ts.isAfter(maxTs)) maxTs = ts;
      }
    }

    return SyncPayload(
      workspaces: ws,
      ingredients: ing,
      purchases: pur,
      purchaseLines: pl,
      recipes: rec,
      recipeLines: rl,
      maxServerUpdatedAt: maxTs,
    );
  }

  @override
  Stream<void> watchWorkspaceChanges(String workspaceId) =>
      _changes.stream.where((id) => id == workspaceId).map((_) {});

  void _upsertAll(
    Map<String, Map<String, Object?>> store,
    List<Map<String, Object?>> rows,
  ) {
    for (final row in rows) {
      final id = row['id']! as String;
      final incomingUpdated = DateTime.parse(
        row['updated_at']! as String,
      ).toUtc();
      final existing = store[id];
      if (existing != null) {
        final existingUpdated = DateTime.parse(
          existing['updated_at']! as String,
        ).toUtc();
        // Mirror Postgres lww_sync_guard: ignore stale write.
        if (incomingUpdated.isBefore(existingUpdated)) continue;
      }
      store[id] = {
        ...row,
        'server_updated_at': _tickServerClock().toIso8601String(),
      };
    }
  }

  void _checkOnline() {
    if (offline) {
      throw const RemoteSyncException(SyncFailureCode.offline, 'No network');
    }
  }

  Future<void> dispose() => _changes.close();
}

final class _FakeAuthGateway implements CloudAuthGateway {
  _FakeAuthGateway([this._user]);

  CloudUser? _user;
  final _controller = StreamController<CloudUser?>.broadcast();

  @override
  CloudUser? get currentUser => _user;

  @override
  String? get currentAccessToken => _user == null ? null : 'fake-jwt';

  @override
  Stream<CloudUser?> get authStateChanges => _controller.stream;

  @override
  Future<void> restoreSession() async {}

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    _user = CloudUser(id: 'user-1', email: email);
    _controller.add(_user);
    return AuthSignedIn(_user!);
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) => signIn(email: email, password: password);

  @override
  Future<AuthFailureCode?> resetPasswordForEmail({
    required String email,
  }) async => null;

  @override
  Future<AuthFailureCode?> updatePassword({
    required String newPassword,
  }) async => null;

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  @override
  Future<AuthFailureCode?> deleteAccount() async {
    _user = null;
    _controller.add(null);
    return null;
  }

  @override
  Future<void> dispose() => _controller.close();
}

Future<void> _seedWorkspace(
  ScandaglioDatabase db, {
  required String id,
  required String name,
  required DateTime at,
}) => DriftWorkspaceRepository(db.workspaceDao).save(
  Workspace(
    id: id,
    name: name,
    currency: 'EUR',
    vatRate: Percentage.parsePercent('10'),
    targetFoodCost: Percentage.parsePercent('30'),
    defaultQFactor: Percentage.parsePercent('3'),
    costingMethod: CostingMethod.lastPrice,
    createdAt: at,
    updatedAt: at,
  ),
);

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SyncEngine multi-device synchronization', () {
    late _FakeCloudBackend cloud;
    late _FakeAuthGateway auth;
    late ScandaglioDatabase macDb;
    late ScandaglioDatabase iphoneDb;
    late FakeClock macClock;
    late FakeClock iphoneClock;
    late SyncEngine macSync;
    late SyncEngine iphoneSync;

    setUp(() {
      cloud = _FakeCloudBackend();
      auth = _FakeAuthGateway(
        const CloudUser(id: 'user-1', email: 'chef@osteria.it'),
      );
      macDb = ScandaglioDatabase(NativeDatabase.memory());
      iphoneDb = ScandaglioDatabase(NativeDatabase.memory());
      macClock = FakeClock(DateTime.utc(2026, 12, 24, 10));
      iphoneClock = FakeClock(DateTime.utc(2026, 12, 24, 10));
      macSync = SyncEngine(
        syncDao: macDb.syncDao,
        auth: auth,
        remote: cloud,
        clock: macClock,
      );
      iphoneSync = SyncEngine(
        syncDao: iphoneDb.syncDao,
        auth: auth,
        remote: cloud,
        clock: iphoneClock,
      );
    });

    tearDown(() async {
      await macDb.close();
      await iphoneDb.close();
      await auth.dispose();
      await cloud.dispose();
    });

    test(
      'syncs MacBook workspace to fresh iPhone and adopts cloud workspace',
      () async {
        final t0 = macClock.nowUtc();
        await _seedWorkspace(macDb, id: 'ws-mac', name: 'Osteria', at: t0);
        await _seedWorkspace(
          iphoneDb,
          id: 'ws-iphone-placeholder',
          name: 'My Kitchen',
          at: t0,
        );

        final macIngRepo = DriftIngredientRepository(macDb.ingredientDao);
        final macPurRepo = DriftPurchaseRepository(macDb.purchaseDao);
        final macRecRepo = DriftRecipeRepository(macDb.recipeDao);

        await macIngRepo.save(
          Ingredient(
            id: 'ing-1',
            workspaceId: 'ws-mac',
            name: 'Guanciale',
            category: 'Meat',
            dimension: Dimension.mass,
            yieldRate: Percentage.parsePercent('85'),
            defaultUnitCost: Money.parse('0.018', 'EUR'),
            densityGPerMl: Decimal.parse('0.95'),
            createdAt: t0,
            updatedAt: t0,
          ),
        );
        await macPurRepo.save(
          Purchase(
            id: 'pur-1',
            workspaceId: 'ws-mac',
            purchasedAt: t0,
            currency: 'EUR',
            supplier: 'Norcineria',
            lines: [
              PurchaseLine(
                id: 'pl-1',
                ingredientId: 'ing-1',
                packCount: Decimal.one,
                packSize: Quantity(Decimal.fromInt(1), Unit.kilogram),
                totalPrice: Money.parse('18.00', 'EUR'),
              ),
            ],
            createdAt: t0,
            updatedAt: t0,
          ),
        );
        await macRecRepo.save(
          Recipe(
            id: 'rec-1',
            workspaceId: 'ws-mac',
            name: 'Carbonara',
            portions: Decimal.fromInt(2),
            targetFoodCost: Percentage.parsePercent('26'),
            menuPrice: Money.parse('16.00', 'EUR'),
            lines: [
              RecipeLine(
                id: 'rl-1',
                ingredientId: 'ing-1',
                quantity: Quantity(Decimal.fromInt(200), Unit.gram),
              ),
            ],
            createdAt: t0,
            updatedAt: t0,
          ),
        );

        // 1. MacBook pushes initial dataset to empty cloud.
        final macOut = await macSync.syncNow(localWorkspaceId: 'ws-mac');
        expect(macOut.workspaceId, 'ws-mac');
        expect(macOut.workspaceSwitched, isFalse);
        expect(macOut.pushedCount, 6);

        // 2. iPhone signs in: adopts ws-mac and pulls all 6 rows.
        final iphoneOut = await iphoneSync.syncNow(
          localWorkspaceId: 'ws-iphone-placeholder',
        );
        expect(iphoneOut.workspaceId, 'ws-mac');
        expect(iphoneOut.workspaceSwitched, isTrue);
        expect(iphoneOut.pulledCount, 6);

        final iphoneRec = await DriftRecipeRepository(
          iphoneDb.recipeDao,
        ).findById('rec-1');
        expect(iphoneRec?.name, 'Carbonara');
        expect(iphoneRec?.targetFoodCost, Percentage.parsePercent('26'));
        expect(iphoneRec?.lines.single.quantity.amount, Decimal.fromInt(200));

        final iphonePur = await DriftPurchaseRepository(
          iphoneDb.purchaseDao,
        ).findById('pur-1');
        expect(iphonePur?.supplier, 'Norcineria');
        expect(iphonePur?.lines.single.totalPrice, Money.parse('18.00', 'EUR'));

        // Placeholder workspace is soft-deleted so findFirst returns ws-mac.
        final activeOnPhone = await iphoneDb.workspaceDao.findFirst();
        expect(activeOnPhone?.id, 'ws-mac');
      },
    );

    test(
      're-homes offline recipes on second device without losing local work',
      () async {
        final t0 = macClock.nowUtc();
        await _seedWorkspace(macDb, id: 'ws-mac', name: 'Osteria', at: t0);
        await macSync.syncNow(localWorkspaceId: 'ws-mac');

        // iPhone created an ingredient & recipe offline before signing in.
        await _seedWorkspace(
          iphoneDb,
          id: 'ws-phone-local',
          name: 'My Kitchen',
          at: t0,
        );
        await DriftIngredientRepository(iphoneDb.ingredientDao).save(
          Ingredient(
            id: 'ing-phone',
            workspaceId: 'ws-phone-local',
            name: 'Pecorino',
            dimension: Dimension.mass,
            yieldRate: Percentage.hundred,
            createdAt: t0,
            updatedAt: t0,
          ),
        );
        await DriftRecipeRepository(iphoneDb.recipeDao).save(
          Recipe(
            id: 'rec-phone',
            workspaceId: 'ws-phone-local',
            name: 'Cacio e Pepe',
            portions: Decimal.one,
            lines: [
              RecipeLine(
                id: 'rl-phone',
                ingredientId: 'ing-phone',
                quantity: Quantity(Decimal.fromInt(40), Unit.gram),
              ),
            ],
            createdAt: t0,
            updatedAt: t0,
          ),
        );

        iphoneClock.advance(const Duration(seconds: 10));
        final phoneOut = await iphoneSync.syncNow(
          localWorkspaceId: 'ws-phone-local',
        );
        expect(phoneOut.workspaceId, 'ws-mac');
        expect(phoneOut.workspaceSwitched, isTrue);

        // MacBook pulls and receives iPhone's previously offline recipe.
        await macSync.syncNow(localWorkspaceId: 'ws-mac');
        final recOnMac = await DriftRecipeRepository(
          macDb.recipeDao,
        ).findById('rec-phone');
        expect(recOnMac?.name, 'Cacio e Pepe');
        expect(recOnMac?.workspaceId, 'ws-mac');
      },
    );

    test(
      'enforces LWW conflict resolution and propagates soft deletes',
      () async {
        final t0 = macClock.nowUtc();
        await _seedWorkspace(macDb, id: 'ws-1', name: 'Osteria', at: t0);
        final ing = Ingredient(
          id: 'ing-1',
          workspaceId: 'ws-1',
          name: 'Tomato',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          createdAt: t0,
          updatedAt: t0,
        );
        await DriftIngredientRepository(macDb.ingredientDao).save(ing);
        await macSync.syncNow(localWorkspaceId: 'ws-1');
        await iphoneSync.syncNow(localWorkspaceId: 'ws-1');

        // MacBook edits at t0 + 120s (newer) and pushes.
        macClock.advance(const Duration(seconds: 120));
        await DriftIngredientRepository(macDb.ingredientDao).save(
          Ingredient(
            id: ing.id,
            workspaceId: ing.workspaceId,
            name: 'San Marzano',
            dimension: ing.dimension,
            yieldRate: ing.yieldRate,
            createdAt: ing.createdAt,
            updatedAt: macClock.nowUtc(),
          ),
        );
        await macSync.syncNow(localWorkspaceId: 'ws-1');

        // iPhone edits offline at t0 + 30s (older / stale) and syncs.
        iphoneClock.advance(const Duration(seconds: 30));
        await DriftIngredientRepository(iphoneDb.ingredientDao).save(
          Ingredient(
            id: ing.id,
            workspaceId: ing.workspaceId,
            name: 'Old Name',
            dimension: ing.dimension,
            yieldRate: ing.yieldRate,
            createdAt: ing.createdAt,
            updatedAt: iphoneClock.nowUtc(),
          ),
        );
        await iphoneSync.syncNow(localWorkspaceId: 'ws-1');

        // Both devices converge on newer name 'San Marzano'.
        expect(
          (await DriftIngredientRepository(
            iphoneDb.ingredientDao,
          ).findById('ing-1'))?.name,
          'San Marzano',
        );

        // Soft delete on iPhone propagates to MacBook.
        iphoneClock.advance(const Duration(seconds: 200));
        final deletedAt = iphoneClock.nowUtc();
        await DriftIngredientRepository(iphoneDb.ingredientDao).save(
          Ingredient(
            id: ing.id,
            workspaceId: ing.workspaceId,
            name: 'San Marzano',
            dimension: ing.dimension,
            yieldRate: ing.yieldRate,
            createdAt: ing.createdAt,
            updatedAt: deletedAt,
            deletedAt: deletedAt,
          ),
        );
        await iphoneSync.syncNow(localWorkspaceId: 'ws-1');

        await macSync.syncNow(localWorkspaceId: 'ws-1');
        final activeOnMac = await DriftIngredientRepository(
          macDb.ingredientDao,
        ).watchAll('ws-1').first;
        expect(activeOnMac, isEmpty);
      },
    );

    test(
      'preserves unsynced local changes while offline and pushes once online',
      () async {
        final t0 = macClock.nowUtc();
        await _seedWorkspace(macDb, id: 'ws-1', name: 'Osteria', at: t0);
        await macSync.syncNow(localWorkspaceId: 'ws-1');

        // Go offline and create a new ingredient locally.
        cloud.offline = true;
        macClock.advance(const Duration(seconds: 15));
        await DriftIngredientRepository(macDb.ingredientDao).save(
          Ingredient(
            id: 'ing-offline',
            workspaceId: 'ws-1',
            name: 'Saffron',
            dimension: Dimension.mass,
            yieldRate: Percentage.hundred,
            createdAt: macClock.nowUtc(),
            updatedAt: macClock.nowUtc(),
          ),
        );

        await expectLater(
          () => macSync.syncNow(localWorkspaceId: 'ws-1'),
          throwsA(
            isA<RemoteSyncException>().having(
              (e) => e.code,
              'code',
              SyncFailureCode.offline,
            ),
          ),
        );

        // Come back online and sync: queued ingredient pushes cleanly.
        cloud.offline = false;
        final out = await macSync.syncNow(localWorkspaceId: 'ws-1');
        expect(out.pushedCount, 1);
        expect(cloud.ingredients.containsKey('ing-offline'), isTrue);
      },
    );

    test(
      'rejects sync when unauthenticated and clears cursors on reset',
      () async {
        await auth.signOut();
        await expectLater(
          () => macSync.syncNow(localWorkspaceId: 'ws-1'),
          throwsA(
            isA<RemoteSyncException>().having(
              (e) => e.code,
              'code',
              SyncFailureCode.unauthenticated,
            ),
          ),
        );

        await macDb.syncDao.saveState(
          activeWorkspaceId: 'ws-1',
          lastPulledAt: DateTime.utc(2026),
          lastPushedAt: DateTime.utc(2026),
          lastSyncedAt: DateTime.utc(2026),
        );
        await macSync.resetLocalSyncState();
        expect(await macDb.syncDao.readState(), isNull);
      },
    );
  });

  group('SyncConfig & AuthSessionStore persistence', () {
    test(
      'FileSyncConfigStore and FileAuthSessionStore round-trip cleanly',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'scandaglio_sync_test',
        );
        addTearDown(() => dir.delete(recursive: true));

        final cfgStore = FileSyncConfigStore(File('${dir.path}/cfg.json'));
        expect(await cfgStore.load(), isNull);

        const cfg = SyncConfig(
          url: 'https://demo.supabase.co',
          publishableKey: 'sb_publishable_demo',
        );
        expect(cfg.isConfigured, isTrue);
        await cfgStore.save(cfg);
        expect(await cfgStore.load(), cfg);
        await cfgStore.clear();
        expect(await cfgStore.load(), isNull);

        final authStore = FileAuthSessionStore(File('${dir.path}/auth.json'));
        expect(await authStore.load(), isNull);

        const session = StoredAuthSession(
          refreshToken: 'rt-123',
          accessToken: 'at-456',
          userId: 'u-1',
          email: 'chef@osteria.it',
        );
        await authStore.save(session);
        final loaded = await authStore.load();
        expect(loaded?.refreshToken, 'rt-123');
        expect(
          loaded?.user,
          const CloudUser(id: 'u-1', email: 'chef@osteria.it'),
        );
        await authStore.clear();
        expect(await authStore.load(), isNull);
      },
    );
  });
}
