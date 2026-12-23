import 'package:scandaglio_core/src/costing/costing_strategy.dart';
import 'package:scandaglio_core/src/costing/purchase_history.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// Resolves the as-purchased unit cost of every purchased ingredient.
final class UnitCostResolver {
  /// Creates the resolver.
  const UnitCostResolver();

  /// AP cost per base unit, keyed by ingredient id. Ingredients never
  /// purchased are absent.
  Map<String, Money> resolve(
    PurchaseHistory history,
    CostingStrategy strategy,
  ) {
    final result = <String, Money>{};
    for (final id in history.ingredientIds) {
      final cost = strategy.unitCost(history.pricePointsFor(id));
      if (cost != null) result[id] = cost;
    }
    return result;
  }
}
