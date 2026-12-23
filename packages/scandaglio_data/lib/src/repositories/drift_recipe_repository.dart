import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/daos/recipe_dao.dart';
import 'package:scandaglio_data/src/mappers/recipe_mapper.dart';

/// Drift-backed implementation of [RecipeRepository].
final class DriftRecipeRepository implements RecipeRepository {
  const DriftRecipeRepository(
    this._dao, {
    RecipeMapper mapper = const RecipeMapper(),
  }) : _mapper = mapper;

  final RecipeDao _dao;
  final RecipeMapper _mapper;

  @override
  Stream<List<Recipe>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) => _dao
      .watchAll(workspaceId, includeDeleted: includeDeleted)
      .map(
        (items) => List.unmodifiable([
          for (final (header, lines) in items) _mapper.toDomain(header, lines),
        ]),
      );

  @override
  Future<List<Recipe>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async {
    final items = await _dao.findAll(
      workspaceId,
      includeDeleted: includeDeleted,
    );
    return List.unmodifiable([
      for (final (header, lines) in items) _mapper.toDomain(header, lines),
    ]);
  }

  @override
  Future<Recipe?> findById(String id) async {
    final record = await _dao.findById(id);
    if (record == null) return null;
    return _mapper.toDomain(record.$1, record.$2);
  }

  @override
  Future<void> save(Recipe recipe) => _dao.upsertWithLines(
    recipe: _mapper.toHeaderCompanion(recipe),
    lines: _mapper.toLineCompanions(recipe),
    recipeId: recipe.id,
    updatedAtIso: recipe.updatedAt.toUtc().toIso8601String(),
  );
}
