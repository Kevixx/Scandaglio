import 'package:drift/drift.dart';

/// Sync-ready table of workspaces (restaurants).
class WorkspacesTable extends Table {
  @override
  String get tableName => 'workspaces';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get currency => text()();
  TextColumn get vatRate => text()();
  TextColumn get targetFoodCost => text()();
  TextColumn get defaultQFactor => text()();
  TextColumn get costingMethod => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
