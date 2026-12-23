import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';
import 'package:scandaglio_data/src/tables/recipe_lines_table.dart';
import 'package:scandaglio_data/src/tables/recipes_table.dart';

part 'recipe_dao.g.dart';

/// Low-level Drift queries for [RecipesTable] and [RecipeLinesTable].
@DriftAccessor(tables: [RecipesTable, RecipeLinesTable])
class RecipeDao extends DatabaseAccessor<ScandaglioDatabase>
    with _$RecipeDaoMixin {
  /// Creates the DAO attached to [attachedDatabase].
  RecipeDao(super.attachedDatabase);

  Stream<List<(RecipesTableData, List<RecipeLinesTableData>)>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) => _allQuery(
    workspaceId,
    includeDeleted: includeDeleted,
  ).watch().map(_groupRows);

  Future<List<(RecipesTableData, List<RecipeLinesTableData>)>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async => _groupRows(
    await _allQuery(workspaceId, includeDeleted: includeDeleted).get(),
  );

  JoinedSelectStatement<HasResultSet, Object?> _allQuery(
    String workspaceId, {
    required bool includeDeleted,
  }) =>
      select(recipesTable).join([
          leftOuterJoin(
            recipeLinesTable,
            recipeLinesTable.recipeId.equalsExp(recipesTable.id) &
                recipeLinesTable.deletedAt.isNull(),
          ),
        ])
        ..where(
          includeDeleted
              ? recipesTable.workspaceId.equals(workspaceId)
              : recipesTable.workspaceId.equals(workspaceId) &
                    recipesTable.deletedAt.isNull(),
        )
        ..orderBy([
          OrderingTerm.asc(recipesTable.name.lower()),
          OrderingTerm.asc(recipeLinesTable.position),
        ]);

  Future<(RecipesTableData, List<RecipeLinesTableData>)?> findById(
    String id,
  ) async {
    final header = await (select(
      recipesTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (header == null) return null;
    final lines =
        await (select(recipeLinesTable)
              ..where((t) => t.recipeId.equals(id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return (header, lines);
  }

  Future<void> upsertWithLines({
    required RecipesTableCompanion recipe,
    required List<RecipeLinesTableCompanion> lines,
    required String recipeId,
    required String updatedAtIso,
  }) => transaction(() async {
    await into(recipesTable).insertOnConflictUpdate(recipe);
    final keptIds = [for (final line in lines) line.id.value];
    await (update(recipeLinesTable)..where(
          (t) =>
              t.recipeId.equals(recipeId) &
              t.deletedAt.isNull() &
              t.id.isNotIn(keptIds),
        ))
        .write(
          RecipeLinesTableCompanion(
            updatedAt: Value(updatedAtIso),
            deletedAt: Value(updatedAtIso),
          ),
        );
    for (final line in lines) {
      await into(recipeLinesTable).insertOnConflictUpdate(line);
    }
  });

  List<(RecipesTableData, List<RecipeLinesTableData>)> _groupRows(
    List<TypedResult> rows,
  ) {
    final headers = <String, RecipesTableData>{};
    final grouped = <String, List<RecipeLinesTableData>>{};
    for (final row in rows) {
      final header = row.readTable(recipesTable);
      headers.putIfAbsent(header.id, () => header);
      final list = grouped.putIfAbsent(header.id, () => []);
      final line = row.readTableOrNull(recipeLinesTable);
      if (line != null) list.add(line);
    }
    return [
      for (final entry in headers.entries)
        (entry.value, grouped[entry.key] ?? const []),
    ];
  }
}
