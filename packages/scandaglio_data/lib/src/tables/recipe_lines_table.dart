import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/tables/ingredients_table.dart';
import 'package:scandaglio_data/src/tables/recipes_table.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

/// Sync-ready table of recipe ingredient lines.
class RecipeLinesTable extends Table {
  @override
  String get tableName => 'recipe_lines';

  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(WorkspacesTable, #id)();
  TextColumn get recipeId => text().references(RecipesTable, #id)();
  TextColumn get ingredientId => text().references(IngredientsTable, #id)();
  IntColumn get position => integer()();
  TextColumn get quantityAmount => text()();
  TextColumn get quantityUnit => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
