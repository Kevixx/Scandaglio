import 'package:drift/drift.dart';

/// Per-device local sync cursor and active cloud workspace pointer (US-802/803).
///
/// This table is strictly local to each device and is never pushed to Supabase.
class SyncStateTable extends Table {
  @override
  String get tableName => 'sync_state';

  TextColumn get key => text()();
  TextColumn get activeWorkspaceId => text().nullable()();
  TextColumn get lastPulledAt => text().nullable()();
  TextColumn get lastPushedAt => text().nullable()();
  TextColumn get lastSyncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
