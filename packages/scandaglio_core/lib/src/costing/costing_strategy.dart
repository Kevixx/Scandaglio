import 'package:scandaglio_core/src/costing/last_price_strategy.dart';
import 'package:scandaglio_core/src/costing/price_point.dart';
import 'package:scandaglio_core/src/costing/weighted_average_strategy.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/workspace/costing_method.dart';

/// Chooses an as-purchased unit cost from an ingredient's price points.
///
/// New methods (e.g. FIFO) are added as new implementations (Open/Closed).
abstract interface class CostingStrategy {
  /// The strategy implementing [method].
  static CostingStrategy forMethod(CostingMethod method) => switch (method) {
    CostingMethod.lastPrice => const LastPriceStrategy(),
    CostingMethod.weightedAverage => const WeightedAverageStrategy(),
  };

  /// AP cost per base unit, or `null` when [points] is empty.
  Money? unitCost(List<PricePoint> points);
}
