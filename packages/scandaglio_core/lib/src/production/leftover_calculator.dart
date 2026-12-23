import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/production/ingredient_leftover.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Computes per-ingredient leftovers (or shortages) after producing a
/// given number of portions of a recipe (US-502).
final class LeftoverCalculator {
  /// Creates the calculator.
  const LeftoverCalculator();

  /// Leftover EP of every distinct ingredient in [recipe] after producing
  /// [portions] portions from [availableEp].
  ///
  /// Pass [ingredientsById] to convert cross-dimension recipe line units into
  /// each ingredient's base stock unit (US-104).
  ///
  /// Throws [ArgumentError] if [portions] is negative.
  List<IngredientLeftover> calculate({
    required Recipe recipe,
    required Map<String, Quantity> availableEp,
    required Decimal portions,
    Map<String, Ingredient> ingredientsById = const {},
  }) {
    if (portions.isNegative) {
      throw ArgumentError.value(portions, 'portions', 'must not be negative');
    }
    final perPortion = _neededPerPortionByIngredient(recipe, ingredientsById);
    return [
      for (final entry in perPortion.entries)
        _leftoverFor(
          ingredientId: entry.key,
          neededPerPortion: entry.value,
          available: _matchingAvailable(
            availableEp[entry.key]?.toBase(),
            entry.value,
          ),
          portions: portions,
        ),
    ];
  }

  Quantity _matchingAvailable(Quantity? stock, Quantity needed) {
    if (stock != null && stock.dimension == needed.dimension) return stock;
    return Quantity.zero(needed.dimension);
  }

  IngredientLeftover _leftoverFor({
    required String ingredientId,
    required Quantity neededPerPortion,
    required Quantity available,
    required Decimal portions,
  }) {
    final requiredQty = neededPerPortion * portions;
    return IngredientLeftover(
      ingredientId: ingredientId,
      availableEp: available,
      requiredEp: requiredQty,
      remainingEp: available - requiredQty,
    );
  }

  Map<String, Quantity> _neededPerPortionByIngredient(
    Recipe recipe,
    Map<String, Ingredient> ingredientsById,
  ) {
    final totals = <String, Quantity>{};
    for (final line in recipe.lines) {
      final ingredient = ingredientsById[line.ingredientId];
      final base =
          ingredient != null && ingredient.acceptsUnit(line.quantity.unit)
          ? ingredient.toBaseQuantity(line.quantity)
          : line.quantity.toBase();
      final existing = totals[line.ingredientId];
      if (existing == null) {
        totals[line.ingredientId] = base;
      } else if (existing.dimension == base.dimension) {
        totals[line.ingredientId] = existing + base;
      }
    }
    return {
      for (final entry in totals.entries)
        entry.key: Quantity(
          entry.value.amount.dividedBy(recipe.portions),
          entry.value.unit,
        ),
    };
  }
}
