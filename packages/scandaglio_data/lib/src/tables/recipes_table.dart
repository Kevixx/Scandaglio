import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

/// Sync-ready table of recipes.
class RecipesTable extends Table {
  @override
  String get tableName => 'recipes';

  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(WorkspacesTable, #id)();
  TextColumn get name => text()();
  TextColumn get portions => text()();
  TextColumn get qFactorFraction => text().nullable()();
  TextColumn get targetFoodCostFraction => text().nullable()();
  TextColumn get menuPriceAmount => text().nullable()();
  TextColumn get menuPriceCurrency => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
