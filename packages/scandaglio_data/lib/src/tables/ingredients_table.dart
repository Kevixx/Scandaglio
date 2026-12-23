import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

/// Sync-ready table of ingredients.
class IngredientsTable extends Table {
  @override
  String get tableName => 'ingredients';

  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(WorkspacesTable, #id)();
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get dimension => text()();
  TextColumn get yieldFraction => text()();
  TextColumn get defaultUnitCostAmount => text().nullable()();
  TextColumn get defaultUnitCostCurrency => text().nullable()();
  TextColumn get densityGPerMl => text().nullable()();
  TextColumn get gramsPerPiece => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
