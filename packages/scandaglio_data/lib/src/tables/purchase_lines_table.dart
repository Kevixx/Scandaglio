import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/tables/ingredients_table.dart';
import 'package:scandaglio_data/src/tables/purchases_table.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

/// Sync-ready table of priced purchase lines.
class PurchaseLinesTable extends Table {
  @override
  String get tableName => 'purchase_lines';

  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(WorkspacesTable, #id)();
  TextColumn get purchaseId => text().references(PurchasesTable, #id)();
  TextColumn get ingredientId => text().references(IngredientsTable, #id)();
  IntColumn get position => integer()();
  TextColumn get packCount => text()();
  TextColumn get packSizeAmount => text()();
  TextColumn get packSizeUnit => text()();
  TextColumn get totalPriceAmount => text()();
  TextColumn get currency => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
