import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/production/ingredient_production_status.dart';
import 'package:scandaglio_core/src/production/production_plan.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Computes how many whole portions of a recipe can be produced from
/// available edible-portion (EP) stock, which ingredient limits output,
/// and the resulting leftovers (US-501, US-502; see DOMAIN.md):
///
/// ```text
/// portions possible = floor( min_i ( available EP_i ÷ EP per portion_i ) )
/// leftover EP_i     = available EP_i − portions possible × EP per portion_i
/// ```
final class PortionPlanner {
  /// Creates the planner.
  const PortionPlanner();

  /// Plans production of [recipe] given [availableEp] stock per ingredient.
  ///
  /// Pass [ingredientsById] so recipe lines written in cross-dimension units
  /// (e.g. grams of an egg measured by count) convert into each ingredient's
  /// base stock unit (US-104).
  ProductionPlan plan({
    required Recipe recipe,
    required Map<String, Quantity> availableEp,
    Map<String, Ingredient> ingredientsById = const {},
  }) {
    final perPortion = _neededPerPortionByIngredient(recipe, ingredientsById);
    if (perPortion.isEmpty) {
      return ProductionPlan(maxPortions: 0, ingredients: const []);
    }

    final ratios = <String, Decimal>{};
    final availables = <String, Quantity>{};
    Decimal? minRatio;

    for (final entry in perPortion.entries) {
      final needed = entry.value;
      final stock = availableEp[entry.key]?.toBase();
      final available = stock != null && stock.dimension == needed.dimension
          ? stock
          : Quantity.zero(needed.dimension);
      availables[entry.key] = available;
      final ratio = available.ratioTo(needed);
      ratios[entry.key] = ratio;
      if (minRatio == null || ratio < minRatio) {
        minRatio = ratio;
      }
    }

    // Non-null because perPortion is non-empty above.
    final lowestRatio = minRatio!;
    final floored = lowestRatio.floor().toBigInt().toInt();
    final maxPortions = floored < 0 ? 0 : floored;
    final maxDecimal = Decimal.fromInt(maxPortions);

    final statuses = [
      for (final entry in perPortion.entries)
        IngredientProductionStatus(
          ingredientId: entry.key,
          availableEp: availables[entry.key]!, // Populated in loop above.
          neededPerPortionEp: entry.value,
          possiblePortions: ratios[entry.key]!, // Populated in loop above.
          isLimiting: ratios[entry.key] == lowestRatio,
          leftoverAtMaxEp:
              availables[entry.key]! - // Populated in loop above.
              (entry.value * maxDecimal),
        ),
    ];

    return ProductionPlan(maxPortions: maxPortions, ingredients: statuses);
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
