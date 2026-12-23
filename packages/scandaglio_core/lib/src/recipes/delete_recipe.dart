import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_repository.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Deletes (soft-deletes) a recipe.
final class DeleteRecipe {
  /// Creates the use case.
  const DeleteRecipe({
    required RecipeRepository repository,
    required Clock clock,
  }) : _repository = repository,
       _clock = clock;

  final RecipeRepository _repository;
  final Clock _clock;

  /// Deletes the recipe with [id].
  Future<Result<Recipe>> call(String id) async {
    final existing = await _repository.findById(id);
    if (existing == null) return Err(NotFoundFailure(id));
    final deleted = existing.markDeleted(_clock.nowUtc());
    await _repository.save(deleted);
    return Ok(deleted);
  }
}
