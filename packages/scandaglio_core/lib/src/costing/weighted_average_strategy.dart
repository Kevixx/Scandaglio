import 'package:scandaglio_core/src/costing/costing_strategy.dart';
import 'package:scandaglio_core/src/costing/price_point.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// Total spent ÷ total quantity bought across all price points.
final class WeightedAverageStrategy implements CostingStrategy {
  /// Creates the strategy.
  const WeightedAverageStrategy();

  @override
  Money? unitCost(List<PricePoint> points) {
    if (points.isEmpty) return null;
    final totalPrice = points
        .map((p) => p.totalPrice)
        .reduce((sum, price) => sum + price);
    final totalQuantity = points
        .map((p) => p.quantity)
        .reduce((sum, quantity) => sum + quantity);
    return totalPrice.dividedBy(totalQuantity.baseAmount);
  }
}
