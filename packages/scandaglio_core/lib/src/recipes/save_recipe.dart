import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_line.dart';
import 'package:scandaglio_core/src/recipes/recipe_line_input.dart';
import 'package:scandaglio_core/src/recipes/recipe_repository.dart';
import 'package:scandaglio_core/src/recipes/recipe_validator.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/id_generator.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Creates or updates a recipe (US-301, US-302, US-402).
final class SaveRecipe {
  /// Creates the use case.
  const SaveRecipe({
    required RecipeRepository repository,
    required Clock clock,
    required IdGenerator ids,
    RecipeValidator validator = const RecipeValidator(),
  }) : _repository = repository,
       _clock = clock,
       _ids = ids,
       _validator = validator;

  final RecipeRepository _repository;
  final Clock _clock;
  final IdGenerator _ids;
  final RecipeValidator _validator;

  /// Saves the recipe; pass [id] to update an existing one.
  Future<Result<Recipe>> call({
    required String workspaceId,
    required String currency,
    required String name,
    required Decimal portions,
    required List<RecipeLineInput> lines,
    required Map<String, Ingredient> ingredientsById,
    Percentage? qFactor,
    Percentage? targetFoodCost,
    Money? menuPrice,
    String notes = '',
    String? id,
  }) async {
    final codes = _validator.validate(
      name: name,
      portions: portions,
      lines: lines,
      ingredientsById: ingredientsById,
      currency: currency,
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
    );
    if (codes.isNotEmpty) return Err(ValidationFailure(codes));

    final now = _clock.nowUtc();
    var createdAt = now;
    if (id != null) {
      final existing = await _repository.findById(id);
      if (existing == null) return Err(NotFoundFailure(id));
      createdAt = existing.createdAt;
    }
    final recipe = Recipe(
      id: id ?? _ids.newId(),
      workspaceId: workspaceId,
      name: name.trim(),
      portions: portions,
      lines: [
        for (final line in lines)
          RecipeLine(
            id: line.id ?? _ids.newId(),
            ingredientId: line.ingredientId,
            quantity: line.quantity,
          ),
      ],
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
      notes: notes.trim(),
      createdAt: createdAt,
      updatedAt: now,
    );
    await _repository.save(recipe);
    return Ok(recipe);
  }
}
