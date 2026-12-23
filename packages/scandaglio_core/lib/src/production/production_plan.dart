import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/production/ingredient_production_status.dart';

/// Result of checking how many portions of a recipe can be produced from
/// current stock (US-501).
@immutable
final class ProductionPlan {
  /// Creates a production plan.
  ProductionPlan({
    required this.maxPortions,
    required List<IngredientProductionStatus> ingredients,
  }) : ingredients = List.unmodifiable(ingredients);

  /// Maximum whole portions that can be produced without running out of
  /// any ingredient (`floor(min possiblePortions)`).
  final int maxPortions;

  /// Per-ingredient status, in first-appearance order in the recipe.
  final List<IngredientProductionStatus> ingredients;

  /// Ids of ingredients that cap [maxPortions].
  Set<String> get limitingIngredientIds => {
    for (final item in ingredients)
      if (item.isLimiting) item.ingredientId,
  };
}
