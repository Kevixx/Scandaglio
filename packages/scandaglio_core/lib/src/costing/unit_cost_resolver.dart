import 'package:scandaglio_core/src/costing/costing_strategy.dart';
import 'package:scandaglio_core/src/costing/purchase_history.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// Resolves the as-purchased unit cost of every ingredient.
///
/// Purchase history takes precedence when available; otherwise an ingredient's
/// direct [Ingredient.defaultUnitCost] is used so food costing works without
/// requiring shopping lists.
final class UnitCostResolver {
  /// Creates the resolver.
  const UnitCostResolver();

  /// AP cost per base unit, keyed by ingredient id.
  Map<String, Money> resolve(
    PurchaseHistory history,
    CostingStrategy strategy, {
    Map<String, Ingredient> ingredientsById = const {},
  }) {
    final result = <String, Money>{};
    for (final entry in ingredientsById.entries) {
      final fallback = entry.value.defaultUnitCost;
      if (fallback != null) result[entry.key] = fallback;
    }
    for (final id in history.ingredientIds) {
      final cost = strategy.unitCost(history.pricePointsFor(id));
      if (cost != null) result[id] = cost;
    }
    return result;
  }
}
