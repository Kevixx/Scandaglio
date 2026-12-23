import 'package:decimal/decimal.dart';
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
  /// Throws [ArgumentError] if [portions] is negative.
  List<IngredientLeftover> calculate({
    required Recipe recipe,
    required Map<String, Quantity> availableEp,
    required Decimal portions,
  }) {
    if (portions.isNegative) {
      throw ArgumentError.value(portions, 'portions', 'must not be negative');
    }
    final perPortion = _neededPerPortionByIngredient(recipe);
    return [
      for (final entry in perPortion.entries)
        _leftoverFor(
          ingredientId: entry.key,
          neededPerPortion: entry.value,
          available:
              availableEp[entry.key]?.toBase() ??
              Quantity.zero(entry.value.dimension),
          portions: portions,
        ),
    ];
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

  Map<String, Quantity> _neededPerPortionByIngredient(Recipe recipe) {
    final totals = <String, Quantity>{};
    for (final line in recipe.lines) {
      final base = line.quantity.toBase();
      final existing = totals[line.ingredientId];
      totals[line.ingredientId] = existing == null ? base : existing + base;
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
