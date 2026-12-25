import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';
import 'package:scandaglio_data/src/sync/sync_models.dart';
import 'package:scandaglio_data/src/tables/ingredients_table.dart';
import 'package:scandaglio_data/src/tables/purchase_lines_table.dart';
import 'package:scandaglio_data/src/tables/purchases_table.dart';
import 'package:scandaglio_data/src/tables/recipe_lines_table.dart';
import 'package:scandaglio_data/src/tables/recipes_table.dart';
import 'package:scandaglio_data/src/tables/sync_state_table.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

part 'sync_dao.g.dart';

/// Default primary key for the single-row [SyncStateTable].
const String defaultSyncStateKey = 'default';

/// Low-level Drift DAO managing local sync checkpoints, FK-safe delta export,
/// LWW remote delta application, and first-sign-in workspace reconciliation.
@DriftAccessor(
  tables: [
    SyncStateTable,
    WorkspacesTable,
    IngredientsTable,
    PurchasesTable,
    PurchaseLinesTable,
    RecipesTable,
    RecipeLinesTable,
  ],
)
class SyncDao extends DatabaseAccessor<ScandaglioDatabase> with _$SyncDaoMixin {
  /// Creates the DAO attached to [attachedDatabase].
  SyncDao(super.attachedDatabase);

  Future<SyncStateTableData?> readState() => (select(
    syncStateTable,
  )..where((t) => t.key.equals(defaultSyncStateKey))).getSingleOrNull();

  Stream<SyncStateTableData?> watchState() => (select(
    syncStateTable,
  )..where((t) => t.key.equals(defaultSyncStateKey))).watchSingleOrNull();

  Future<void> saveState({
    required String? activeWorkspaceId,
    required DateTime? lastPulledAt,
    required DateTime? lastPushedAt,
    required DateTime? lastSyncedAt,
  }) => into(syncStateTable).insertOnConflictUpdate(
    SyncStateTableCompanion(
      key: const Value(defaultSyncStateKey),
      activeWorkspaceId: Value(activeWorkspaceId),
      lastPulledAt: Value(lastPulledAt?.toUtc().toIso8601String()),
      lastPushedAt: Value(lastPushedAt?.toUtc().toIso8601String()),
      lastSyncedAt: Value(lastSyncedAt?.toUtc().toIso8601String()),
    ),
  );

  /// Clears sync cursors on sign-out while preserving all local business data.
  Future<void> clearState() => (delete(
    syncStateTable,
  )..where((t) => t.key.equals(defaultSyncStateKey))).go();

  /// Permanently wipes all local business tables and sync state in strict
  /// reverse foreign-key order (safe with `PRAGMA foreign_keys = ON`).
  Future<void> wipeAllLocalData() => transaction(() async {
    await delete(recipeLinesTable).go();
    await delete(purchaseLinesTable).go();
    await delete(recipesTable).go();
    await delete(purchasesTable).go();
    await delete(ingredientsTable).go();
    await delete(workspacesTable).go();
    await delete(syncStateTable).go();
  });

  /// Exports all rows (including soft-deleted tombstones) in [workspaceId]
  /// modified strictly after [updatedAfter], or all rows when `null`.
  Future<SyncPayload> exportDelta(
    String workspaceId, {
    DateTime? updatedAfter,
  }) async {
    final cutoff = updatedAfter?.toUtc();
    bool isAfter(String iso) =>
        cutoff == null || DateTime.parse(iso).toUtc().isAfter(cutoff);

    final wsRows = await (select(
      workspacesTable,
    )..where((t) => t.id.equals(workspaceId))).get();
    final ingRows = await (select(
      ingredientsTable,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final purRows = await (select(
      purchasesTable,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final plRows = await (select(
      purchaseLinesTable,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final recRows = await (select(
      recipesTable,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();
    final rlRows = await (select(
      recipeLinesTable,
    )..where((t) => t.workspaceId.equals(workspaceId))).get();

    return SyncPayload(
      workspaces: [
        for (final r in wsRows)
          if (isAfter(r.updatedAt)) _workspaceToMap(r),
      ],
      ingredients: [
        for (final r in ingRows)
          if (isAfter(r.updatedAt)) _ingredientToMap(r),
      ],
      purchases: [
        for (final r in purRows)
          if (isAfter(r.updatedAt)) _purchaseToMap(r),
      ],
      purchaseLines: [
        for (final r in plRows)
          if (isAfter(r.updatedAt)) _purchaseLineToMap(r),
      ],
      recipes: [
        for (final r in recRows)
          if (isAfter(r.updatedAt)) _recipeToMap(r),
      ],
      recipeLines: [
        for (final r in rlRows)
          if (isAfter(r.updatedAt)) _recipeLineToMap(r),
      ],
    );
  }

  /// Applies [payload] atomically in FK-safe order using LWW on `updated_at`.
  ///
  /// Returns the number of rows inserted or updated locally.
  Future<int> applyRemoteDelta(SyncPayload payload) => transaction(() async {
    var applied = 0;

    for (final map in payload.workspaces) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        workspacesTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(
          workspacesTable,
        ).insertOnConflictUpdate(_workspaceFromMap(map));
        applied++;
      }
    }

    for (final map in payload.ingredients) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        ingredientsTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(
          ingredientsTable,
        ).insertOnConflictUpdate(_ingredientFromMap(map));
        applied++;
      }
    }

    for (final map in payload.purchases) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        purchasesTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(
          purchasesTable,
        ).insertOnConflictUpdate(_purchaseFromMap(map));
        applied++;
      }
    }

    for (final map in payload.purchaseLines) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        purchaseLinesTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(
          purchaseLinesTable,
        ).insertOnConflictUpdate(_purchaseLineFromMap(map));
        applied++;
      }
    }

    for (final map in payload.recipes) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        recipesTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(recipesTable).insertOnConflictUpdate(_recipeFromMap(map));
        applied++;
      }
    }

    for (final map in payload.recipeLines) {
      final id = map['id']! as String;
      final incoming = _parseUtc(map['updated_at']! as String);
      final existing = await (select(
        recipeLinesTable,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null ||
          !incoming.isBefore(_parseUtc(existing.updatedAt))) {
        await into(
          recipeLinesTable,
        ).insertOnConflictUpdate(_recipeLineFromMap(map));
        applied++;
      }
    }

    return applied;
  });

  /// Moves any local data created under an offline placeholder workspace
  /// [fromWorkspaceId] into an existing cloud workspace [cloudWorkspaceMap],
  /// soft-deleting the placeholder locally so no work is lost on first login.
  Future<void> adoptCloudWorkspace({
    required String fromWorkspaceId,
    required Map<String, Object?> cloudWorkspaceMap,
    required DateTime now,
  }) => transaction(() async {
    final targetId = cloudWorkspaceMap['id']! as String;
    await into(
      workspacesTable,
    ).insertOnConflictUpdate(_workspaceFromMap(cloudWorkspaceMap));

    if (fromWorkspaceId == targetId) return;

    final nowIso = now.toUtc().toIso8601String();
    await (update(
      ingredientsTable,
    )..where((t) => t.workspaceId.equals(fromWorkspaceId))).write(
      IngredientsTableCompanion(
        workspaceId: Value(targetId),
        updatedAt: Value(nowIso),
      ),
    );
    await (update(
      purchasesTable,
    )..where((t) => t.workspaceId.equals(fromWorkspaceId))).write(
      PurchasesTableCompanion(
        workspaceId: Value(targetId),
        updatedAt: Value(nowIso),
      ),
    );
    await (update(
      purchaseLinesTable,
    )..where((t) => t.workspaceId.equals(fromWorkspaceId))).write(
      PurchaseLinesTableCompanion(
        workspaceId: Value(targetId),
        updatedAt: Value(nowIso),
      ),
    );
    await (update(
      recipesTable,
    )..where((t) => t.workspaceId.equals(fromWorkspaceId))).write(
      RecipesTableCompanion(
        workspaceId: Value(targetId),
        updatedAt: Value(nowIso),
      ),
    );
    await (update(
      recipeLinesTable,
    )..where((t) => t.workspaceId.equals(fromWorkspaceId))).write(
      RecipeLinesTableCompanion(
        workspaceId: Value(targetId),
        updatedAt: Value(nowIso),
      ),
    );
    await (update(
      workspacesTable,
    )..where((t) => t.id.equals(fromWorkspaceId))).write(
      WorkspacesTableCompanion(
        updatedAt: Value(nowIso),
        deletedAt: Value(nowIso),
      ),
    );
  });

  static DateTime _parseUtc(String iso) => DateTime.parse(iso).toUtc();

  static String _normIso(String iso) => _parseUtc(iso).toIso8601String();

  static String? _normIsoNullable(Object? value) =>
      value is String ? _normIso(value) : null;

  static Map<String, Object?> _workspaceToMap(WorkspacesTableData r) => {
    'id': r.id,
    'name': r.name,
    'currency': r.currency,
    'vat_rate': r.vatRate,
    'target_food_cost': r.targetFoodCost,
    'default_q_factor': r.defaultQFactor,
    'costing_method': r.costingMethod,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static WorkspacesTableCompanion _workspaceFromMap(Map<String, Object?> m) =>
      WorkspacesTableCompanion(
        id: Value(m['id']! as String),
        name: Value(m['name']! as String),
        currency: Value(m['currency']! as String),
        vatRate: Value(m['vat_rate']! as String),
        targetFoodCost: Value(m['target_food_cost']! as String),
        defaultQFactor: Value(m['default_q_factor']! as String),
        costingMethod: Value(m['costing_method']! as String),
        createdAt: Value(_normIso(m['created_at']! as String)),
        updatedAt: Value(_normIso(m['updated_at']! as String)),
        deletedAt: Value(_normIsoNullable(m['deleted_at'])),
      );

  static Map<String, Object?> _ingredientToMap(IngredientsTableData r) => {
    'id': r.id,
    'workspace_id': r.workspaceId,
    'name': r.name,
    'category': r.category,
    'dimension': r.dimension,
    'yield_fraction': r.yieldFraction,
    'default_unit_cost_amount': r.defaultUnitCostAmount,
    'default_unit_cost_currency': r.defaultUnitCostCurrency,
    'density_g_per_ml': r.densityGPerMl,
    'grams_per_piece': r.gramsPerPiece,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static IngredientsTableCompanion _ingredientFromMap(Map<String, Object?> m) =>
      IngredientsTableCompanion(
        id: Value(m['id']! as String),
        workspaceId: Value(m['workspace_id']! as String),
        name: Value(m['name']! as String),
        category: Value(m['category'] as String? ?? ''),
        dimension: Value(m['dimension']! as String),
        yieldFraction: Value(m['yield_fraction']! as String),
        defaultUnitCostAmount: Value(m['default_unit_cost_amount'] as String?),
        defaultUnitCostCurrency: Value(
          m['default_unit_cost_currency'] as String?,
        ),
        densityGPerMl: Value(m['density_g_per_ml'] as String?),
        gramsPerPiece: Value(m['grams_per_piece'] as String?),
        createdAt: Value(_normIso(m['created_at']! as String)),
        updatedAt: Value(_normIso(m['updated_at']! as String)),
        deletedAt: Value(_normIsoNullable(m['deleted_at'])),
      );

  static Map<String, Object?> _purchaseToMap(PurchasesTableData r) => {
    'id': r.id,
    'workspace_id': r.workspaceId,
    'purchased_at': _normIso(r.purchasedAt),
    'currency': r.currency,
    'supplier': r.supplier,
    'note': r.note,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static PurchasesTableCompanion _purchaseFromMap(Map<String, Object?> m) =>
      PurchasesTableCompanion(
        id: Value(m['id']! as String),
        workspaceId: Value(m['workspace_id']! as String),
        purchasedAt: Value(_normIso(m['purchased_at']! as String)),
        currency: Value(m['currency']! as String),
        supplier: Value(m['supplier'] as String? ?? ''),
        note: Value(m['note'] as String? ?? ''),
        createdAt: Value(_normIso(m['created_at']! as String)),
        updatedAt: Value(_normIso(m['updated_at']! as String)),
        deletedAt: Value(_normIsoNullable(m['deleted_at'])),
      );

  static Map<String, Object?> _purchaseLineToMap(PurchaseLinesTableData r) => {
    'id': r.id,
    'workspace_id': r.workspaceId,
    'purchase_id': r.purchaseId,
    'ingredient_id': r.ingredientId,
    'position': r.position,
    'pack_count': r.packCount,
    'pack_size_amount': r.packSizeAmount,
    'pack_size_unit': r.packSizeUnit,
    'total_price_amount': r.totalPriceAmount,
    'currency': r.currency,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static PurchaseLinesTableCompanion _purchaseLineFromMap(
    Map<String, Object?> m,
  ) => PurchaseLinesTableCompanion(
    id: Value(m['id']! as String),
    workspaceId: Value(m['workspace_id']! as String),
    purchaseId: Value(m['purchase_id']! as String),
    ingredientId: Value(m['ingredient_id']! as String),
    position: Value((m['position']! as num).toInt()),
    packCount: Value(m['pack_count']! as String),
    packSizeAmount: Value(m['pack_size_amount']! as String),
    packSizeUnit: Value(m['pack_size_unit']! as String),
    totalPriceAmount: Value(m['total_price_amount']! as String),
    currency: Value(m['currency']! as String),
    createdAt: Value(_normIso(m['created_at']! as String)),
    updatedAt: Value(_normIso(m['updated_at']! as String)),
    deletedAt: Value(_normIsoNullable(m['deleted_at'])),
  );

  static Map<String, Object?> _recipeToMap(RecipesTableData r) => {
    'id': r.id,
    'workspace_id': r.workspaceId,
    'name': r.name,
    'portions': r.portions,
    'q_factor_fraction': r.qFactorFraction,
    'target_food_cost_fraction': r.targetFoodCostFraction,
    'menu_price_amount': r.menuPriceAmount,
    'menu_price_currency': r.menuPriceCurrency,
    'notes': r.notes,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static RecipesTableCompanion _recipeFromMap(Map<String, Object?> m) =>
      RecipesTableCompanion(
        id: Value(m['id']! as String),
        workspaceId: Value(m['workspace_id']! as String),
        name: Value(m['name']! as String),
        portions: Value(m['portions']! as String),
        qFactorFraction: Value(m['q_factor_fraction'] as String?),
        targetFoodCostFraction: Value(
          m['target_food_cost_fraction'] as String?,
        ),
        menuPriceAmount: Value(m['menu_price_amount'] as String?),
        menuPriceCurrency: Value(m['menu_price_currency'] as String?),
        notes: Value(m['notes'] as String? ?? ''),
        createdAt: Value(_normIso(m['created_at']! as String)),
        updatedAt: Value(_normIso(m['updated_at']! as String)),
        deletedAt: Value(_normIsoNullable(m['deleted_at'])),
      );

  static Map<String, Object?> _recipeLineToMap(RecipeLinesTableData r) => {
    'id': r.id,
    'workspace_id': r.workspaceId,
    'recipe_id': r.recipeId,
    'ingredient_id': r.ingredientId,
    'position': r.position,
    'quantity_amount': r.quantityAmount,
    'quantity_unit': r.quantityUnit,
    'created_at': _normIso(r.createdAt),
    'updated_at': _normIso(r.updatedAt),
    'deleted_at': _normIsoNullable(r.deletedAt),
  };

  static RecipeLinesTableCompanion _recipeLineFromMap(Map<String, Object?> m) =>
      RecipeLinesTableCompanion(
        id: Value(m['id']! as String),
        workspaceId: Value(m['workspace_id']! as String),
        recipeId: Value(m['recipe_id']! as String),
        ingredientId: Value(m['ingredient_id']! as String),
        position: Value((m['position']! as num).toInt()),
        quantityAmount: Value(m['quantity_amount']! as String),
        quantityUnit: Value(m['quantity_unit']! as String),
        createdAt: Value(_normIso(m['created_at']! as String)),
        updatedAt: Value(_normIso(m['updated_at']! as String)),
        deletedAt: Value(_normIsoNullable(m['deleted_at'])),
      );
}
