import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_repository.dart';
import 'package:scandaglio_core/src/purchases/purchase_reader.dart';
import 'package:scandaglio_core/src/recipes/recipe_reader.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Deletes an ingredient (US-101).
///
/// An ingredient still used in a recipe or a shopping list cannot be
/// deleted: the user must remove it there first, so no cost silently
/// changes. Storage keeps a `deletedAt` tombstone so future sync can
/// propagate the deletion to other devices.
final class DeleteIngredient {
  /// Creates the use case.
  const DeleteIngredient({
    required IngredientRepository repository,
    required RecipeReader recipes,
    required PurchaseReader purchases,
    required Clock clock,
  }) : _repository = repository,
       _recipes = recipes,
       _purchases = purchases,
       _clock = clock;

  final IngredientRepository _repository;
  final RecipeReader _recipes;
  final PurchaseReader _purchases;
  final Clock _clock;

  /// Deletes the ingredient with [id], or explains where it is still used.
  Future<Result<Ingredient>> call(String id) async {
    final existing = await _repository.findById(id);
    if (existing == null) return Err(NotFoundFailure(id));

    final recipes = await _recipes.findAll(existing.workspaceId);
    final purchases = await _purchases.findAll(existing.workspaceId);
    final recipeNames = [
      for (final recipe in recipes)
        if (recipe.lines.any((line) => line.ingredientId == id)) recipe.name,
    ];
    final purchaseCount = purchases
        .where((p) => p.lines.any((line) => line.ingredientId == id))
        .length;
    if (recipeNames.isNotEmpty || purchaseCount > 0) {
      return Err(
        IngredientInUseFailure(
          recipeNames: recipeNames,
          purchaseCount: purchaseCount,
        ),
      );
    }

    final deleted = existing.markDeleted(_clock.nowUtc());
    await _repository.save(deleted);
    return Ok(deleted);
  }
}
