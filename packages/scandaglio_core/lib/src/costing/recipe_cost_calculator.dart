import 'package:scandaglio_core/src/costing/line_cost.dart';
import 'package:scandaglio_core/src/costing/recipe_cost.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_line.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// Computes a recipe's cost from as-purchased unit costs (see DOMAIN.md):
///
/// ```text
/// EP unit cost     = AP unit cost ÷ yield
/// line cost        = EP quantity × EP unit cost
/// recipe cost (Q)  = Σ line costs × (1 + Q-factor)
/// cost per portion = recipe cost (Q) ÷ portions
/// ```
final class RecipeCostCalculator {
  /// Creates the calculator.
  const RecipeCostCalculator();

  /// Costs [recipe]. Lines whose ingredient is missing from
  /// [ingredientsById] or [apUnitCosts] are reported as unpriced.
  RecipeCost calculate({
    required Recipe recipe,
    required Map<String, Ingredient> ingredientsById,
    required Map<String, Money> apUnitCosts,
    required Percentage qFactor,
    required String currency,
  }) {
    final epUnitCosts = [
      for (final line in recipe.lines)
        _epUnitCost(
          ingredientsById[line.ingredientId],
          apUnitCosts[line.ingredientId],
        ),
    ];
    final costs = [
      for (var i = 0; i < recipe.lines.length; i++)
        _lineCost(
          recipe.lines[i],
          ingredientsById[recipe.lines[i].ingredientId],
          epUnitCosts[i],
        ),
    ];
    final subtotal = costs.nonNulls.fold(
      Money.zero(currency),
      (sum, cost) => sum + cost,
    );
    final lines = [
      for (var i = 0; i < recipe.lines.length; i++)
        LineCost(
          recipeLineId: recipe.lines[i].id,
          ingredientId: recipe.lines[i].ingredientId,
          quantity: recipe.lines[i].quantity,
          epUnitCost: epUnitCosts[i],
          cost: costs[i],
          share: _share(costs[i], subtotal),
        ),
    ];
    final qFactorAmount = subtotal * qFactor.fraction;
    final total = subtotal + qFactorAmount;
    return RecipeCost(
      lines: lines,
      subtotal: subtotal,
      qFactor: qFactor,
      qFactorAmount: qFactorAmount,
      total: total,
      portions: recipe.portions,
      perPortion: total.dividedBy(recipe.portions),
    );
  }

  Money? _epUnitCost(Ingredient? ingredient, Money? apUnitCost) {
    if (ingredient == null || apUnitCost == null) return null;
    return ingredient.edibleUnitCost(apUnitCost);
  }

  Money? _lineCost(
    RecipeLine line,
    Ingredient? ingredient,
    Money? epUnitCost,
  ) {
    if (ingredient == null || epUnitCost == null) return null;
    if (!ingredient.acceptsUnit(line.quantity.unit)) return null;
    final baseQuantity = ingredient.toBaseQuantity(line.quantity);
    return epUnitCost * baseQuantity.amount;
  }

  Percentage? _share(Money? cost, Money subtotal) {
    if (cost == null || subtotal.isZero) return null;
    return Percentage.fromFraction(cost.ratioTo(subtotal));
  }
}
