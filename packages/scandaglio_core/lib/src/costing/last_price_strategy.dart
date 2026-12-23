import 'package:scandaglio_core/src/costing/costing_strategy.dart';
import 'package:scandaglio_core/src/costing/price_point.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// Uses the most recent purchase price. On equal dates the later point in
/// the list wins.
final class LastPriceStrategy implements CostingStrategy {
  /// Creates the strategy.
  const LastPriceStrategy();

  @override
  Money? unitCost(List<PricePoint> points) {
    if (points.isEmpty) return null;
    var latest = points.first;
    for (final point in points.skip(1)) {
      if (!point.purchasedAt.isBefore(latest.purchasedAt)) latest = point;
    }
    return latest.totalPrice.dividedBy(latest.quantity.baseAmount);
  }
}
