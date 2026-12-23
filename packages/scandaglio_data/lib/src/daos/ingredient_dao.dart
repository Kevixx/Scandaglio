import 'package:drift/drift.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';
import 'package:scandaglio_data/src/tables/ingredients_table.dart';

part 'ingredient_dao.g.dart';

/// Low-level Drift queries for [IngredientsTable].
@DriftAccessor(tables: [IngredientsTable])
class IngredientDao extends DatabaseAccessor<ScandaglioDatabase>
    with _$IngredientDaoMixin {
  /// Creates the DAO attached to [attachedDatabase].
  IngredientDao(super.attachedDatabase);

  Stream<List<IngredientsTableData>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) {
    final query = select(ingredientsTable)
      ..where((t) {
        final inWorkspace = t.workspaceId.equals(workspaceId);
        return includeDeleted
            ? inWorkspace
            : inWorkspace & t.deletedAt.isNull();
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name.lower())]);
    return query.watch();
  }

  Future<IngredientsTableData?> findById(String id) => (select(
    ingredientsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(IngredientsTableCompanion row) =>
      into(ingredientsTable).insertOnConflictUpdate(row);
}
