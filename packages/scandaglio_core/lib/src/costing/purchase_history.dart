import 'package:scandaglio_core/src/costing/price_point.dart';
import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Read model over active (non-deleted) purchases, grouped by ingredient.
final class PurchaseHistory {
  /// Builds the history from [purchases]; deleted ones are ignored.
  factory PurchaseHistory(Iterable<Purchase> purchases) {
    final byIngredient = <String, List<PricePoint>>{};
    for (final purchase in purchases.where((p) => !p.isDeleted)) {
      for (final line in purchase.lines) {
        byIngredient
            .putIfAbsent(line.ingredientId, () => [])
            .add(
              PricePoint(
                ingredientId: line.ingredientId,
                purchasedAt: purchase.purchasedAt,
                quantity: line.totalQuantity,
                totalPrice: line.totalPrice,
              ),
            );
      }
    }
    return PurchaseHistory._(byIngredient);
  }

  const PurchaseHistory._(this._byIngredient);

  final Map<String, List<PricePoint>> _byIngredient;

  /// Ids of every ingredient that has at least one purchase.
  Iterable<String> get ingredientIds => _byIngredient.keys;

  /// Price points of [ingredientId], in insertion order.
  List<PricePoint> pricePointsFor(String ingredientId) =>
      List.unmodifiable(_byIngredient[ingredientId] ?? const <PricePoint>[]);

  /// Total quantity bought of [ingredientId] (base unit, as purchased), or
  /// `null` when never bought.
  Quantity? purchasedQuantityFor(String ingredientId) {
    final points = _byIngredient[ingredientId];
    if (points == null || points.isEmpty) return null;
    return points
        .map((p) => p.quantity)
        .reduce((total, quantity) => total + quantity);
  }
}
