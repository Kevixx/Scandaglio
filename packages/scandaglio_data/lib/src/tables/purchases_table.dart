import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

/// Sync-ready table of purchases (shopping trips / deliveries).
class PurchasesTable extends Table {
  @override
  String get tableName => 'purchases';

  TextColumn get id => text()();
  TextColumn get workspaceId => text().references(WorkspacesTable, #id)();
  TextColumn get purchasedAt => text()();
  TextColumn get currency => text()();
  TextColumn get supplier => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
