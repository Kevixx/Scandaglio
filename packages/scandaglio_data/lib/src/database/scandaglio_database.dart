import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/daos/ingredient_dao.dart';
import 'package:scandaglio_data/src/daos/purchase_dao.dart';
import 'package:scandaglio_data/src/daos/recipe_dao.dart';
import 'package:scandaglio_data/src/daos/sync_dao.dart';
import 'package:scandaglio_data/src/daos/workspace_dao.dart';
import 'package:scandaglio_data/src/tables/ingredients_table.dart';
import 'package:scandaglio_data/src/tables/purchase_lines_table.dart';
import 'package:scandaglio_data/src/tables/purchases_table.dart';
import 'package:scandaglio_data/src/tables/recipe_lines_table.dart';
import 'package:scandaglio_data/src/tables/recipes_table.dart';
import 'package:scandaglio_data/src/tables/sync_state_table.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

part 'scandaglio_database.g.dart';

/// Local-first SQLite database for Scandaglio (US-005).
@DriftDatabase(
  tables: [
    WorkspacesTable,
    IngredientsTable,
    PurchasesTable,
    PurchaseLinesTable,
    RecipesTable,
    RecipeLinesTable,
    SyncStateTable,
  ],
  daos: [
    WorkspaceDao,
    IngredientDao,
    PurchaseDao,
    RecipeDao,
    SyncDao,
  ],
)
class ScandaglioDatabase extends _$ScandaglioDatabase {
  /// Opens the database backed by [e].
  ScandaglioDatabase(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(ingredientsTable, ingredientsTable.densityGPerMl);
        await m.addColumn(ingredientsTable, ingredientsTable.gramsPerPiece);
        await m.addColumn(recipesTable, recipesTable.targetFoodCostFraction);
      }
      if (from < 3) {
        await m.addColumn(
          ingredientsTable,
          ingredientsTable.defaultUnitCostAmount,
        );
        await m.addColumn(
          ingredientsTable,
          ingredientsTable.defaultUnitCostCurrency,
        );
      }
      if (from < 4) {
        await m.createTable(syncStateTable);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_ingredients_workspace '
      'ON ingredients (workspace_id, deleted_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_purchases_workspace_date '
      'ON purchases (workspace_id, deleted_at, purchased_at DESC)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_purchase_lines_purchase '
      'ON purchase_lines (purchase_id, deleted_at, position)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_recipes_workspace '
      'ON recipes (workspace_id, deleted_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_recipe_lines_recipe '
      'ON recipe_lines (recipe_id, deleted_at, position)',
    );
  }
}
