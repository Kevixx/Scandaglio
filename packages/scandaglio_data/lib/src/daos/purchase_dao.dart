import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';
import 'package:scandaglio_data/src/tables/purchase_lines_table.dart';
import 'package:scandaglio_data/src/tables/purchases_table.dart';

part 'purchase_dao.g.dart';

/// Low-level Drift queries for [PurchasesTable] and [PurchaseLinesTable].
@DriftAccessor(tables: [PurchasesTable, PurchaseLinesTable])
class PurchaseDao extends DatabaseAccessor<ScandaglioDatabase>
    with _$PurchaseDaoMixin {
  /// Creates the DAO attached to [attachedDatabase].
  PurchaseDao(super.attachedDatabase);

  Stream<List<(PurchasesTableData, List<PurchaseLinesTableData>)>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) => _allQuery(
    workspaceId,
    includeDeleted: includeDeleted,
  ).watch().map(_groupRows);

  Future<List<(PurchasesTableData, List<PurchaseLinesTableData>)>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async => _groupRows(
    await _allQuery(workspaceId, includeDeleted: includeDeleted).get(),
  );

  JoinedSelectStatement<HasResultSet, Object?> _allQuery(
    String workspaceId, {
    required bool includeDeleted,
  }) =>
      select(purchasesTable).join([
          leftOuterJoin(
            purchaseLinesTable,
            purchaseLinesTable.purchaseId.equalsExp(purchasesTable.id) &
                purchaseLinesTable.deletedAt.isNull(),
          ),
        ])
        ..where(
          includeDeleted
              ? purchasesTable.workspaceId.equals(workspaceId)
              : purchasesTable.workspaceId.equals(workspaceId) &
                    purchasesTable.deletedAt.isNull(),
        )
        ..orderBy([
          OrderingTerm.desc(purchasesTable.purchasedAt),
          OrderingTerm.desc(purchasesTable.createdAt),
          OrderingTerm.asc(purchaseLinesTable.position),
        ]);

  Future<(PurchasesTableData, List<PurchaseLinesTableData>)?> findById(
    String id,
  ) async {
    final header = await (select(
      purchasesTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (header == null) return null;
    final lines =
        await (select(purchaseLinesTable)
              ..where((t) => t.purchaseId.equals(id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return (header, lines);
  }

  Future<void> upsertWithLines({
    required PurchasesTableCompanion purchase,
    required List<PurchaseLinesTableCompanion> lines,
    required String purchaseId,
    required String updatedAtIso,
  }) => transaction(() async {
    await into(purchasesTable).insertOnConflictUpdate(purchase);
    final keptIds = [for (final line in lines) line.id.value];
    await (update(purchaseLinesTable)..where(
          (t) =>
              t.purchaseId.equals(purchaseId) &
              t.deletedAt.isNull() &
              t.id.isNotIn(keptIds),
        ))
        .write(
          PurchaseLinesTableCompanion(
            updatedAt: Value(updatedAtIso),
            deletedAt: Value(updatedAtIso),
          ),
        );
    for (final line in lines) {
      await into(purchaseLinesTable).insertOnConflictUpdate(line);
    }
  });

  List<(PurchasesTableData, List<PurchaseLinesTableData>)> _groupRows(
    List<TypedResult> rows,
  ) {
    final headers = <String, PurchasesTableData>{};
    final grouped = <String, List<PurchaseLinesTableData>>{};
    for (final row in rows) {
      final header = row.readTable(purchasesTable);
      headers.putIfAbsent(header.id, () => header);
      final list = grouped.putIfAbsent(header.id, () => []);
      final line = row.readTableOrNull(purchaseLinesTable);
      if (line != null) list.add(line);
    }
    return [
      for (final entry in headers.entries)
        (entry.value, grouped[entry.key] ?? const []),
    ];
  }
}
