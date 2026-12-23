import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// A single observed purchase price of an ingredient (as purchased).
@immutable
final class PricePoint {
  /// Creates a price point.
  const PricePoint({
    required this.ingredientId,
    required this.purchasedAt,
    required this.quantity,
    required this.totalPrice,
  });

  /// The ingredient bought.
  final String ingredientId;

  /// When it was bought (UTC).
  final DateTime purchasedAt;

  /// Quantity bought, in the base unit.
  final Quantity quantity;

  /// Price paid for [quantity].
  final Money totalPrice;
}
