import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';
import 'package:scandaglio_data/src/tables/workspaces_table.dart';

part 'workspace_dao.g.dart';

/// Low-level Drift queries for [WorkspacesTable].
@DriftAccessor(tables: [WorkspacesTable])
class WorkspaceDao extends DatabaseAccessor<ScandaglioDatabase>
    with _$WorkspaceDaoMixin {
  /// Creates the DAO attached to [attachedDatabase].
  WorkspaceDao(super.attachedDatabase);

  Stream<WorkspacesTableData?> watchById(String id) => (select(
    workspacesTable,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<WorkspacesTableData?> findById(String id) => (select(
    workspacesTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<WorkspacesTableData?> findFirst() =>
      (select(workspacesTable)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> upsert(WorkspacesTableCompanion row) =>
      into(workspacesTable).insertOnConflictUpdate(row);
}
