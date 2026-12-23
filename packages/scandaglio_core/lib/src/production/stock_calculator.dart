import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/costing/purchase_history.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Computes available edible-portion (EP) stock per ingredient from
/// purchases and optional already-consumed quantities (see DOMAIN.md):
///
/// ```text
/// available EP = Σ purchased AP × yield − already consumed
/// ```
final class StockCalculator {
  /// Creates the calculator.
  const StockCalculator();

  /// Available EP stock in base units for every ingredient in
  /// [ingredientsById]. Negative balances are clamped to zero.
  Map<String, Quantity> availableEp({
    required PurchaseHistory history,
    required Map<String, Ingredient> ingredientsById,
    Map<String, Quantity> consumedEp = const {},
  }) {
    final result = <String, Quantity>{};
    for (final entry in ingredientsById.entries) {
      final ingredient = entry.value;
      final purchasedAp = history.purchasedQuantityFor(ingredient.id);
      final grossEp = purchasedAp == null
          ? Quantity.zero(ingredient.dimension)
          : purchasedAp.toBase() * ingredient.yieldRate.fraction;
      final consumed =
          consumedEp[ingredient.id]?.toBase() ??
          Quantity.zero(ingredient.dimension);
      final net = grossEp - consumed;
      result[ingredient.id] = net.amount < Decimal.zero
          ? Quantity.zero(ingredient.dimension)
          : net;
    }
    return result;
  }
}
