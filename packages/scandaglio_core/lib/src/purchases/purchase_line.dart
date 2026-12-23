import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// One line of a shopping list: [packCount] packs of [packSize] of an
/// ingredient, bought for [totalPrice] (as purchased, AP).
///
/// Example: 6 packs × 1 l of milk for €12.00.
@immutable
final class PurchaseLine {
  /// Creates a purchase line.
  const PurchaseLine({
    required this.id,
    required this.ingredientId,
    required this.packCount,
    required this.packSize,
    required this.totalPrice,
  });

  /// UUID v7.
  final String id;

  /// The purchased ingredient.
  final String ingredientId;

  /// Number of packs bought (may be fractional, e.g. 1.5 kg loose → 1.5 × 1
  /// kg).
  final Decimal packCount;

  /// Size of one pack.
  final Quantity packSize;

  /// Price paid for the whole line.
  final Money totalPrice;

  /// Total quantity bought, in the base unit (AP).
  Quantity get totalQuantity => packSize.toBase() * packCount;

  /// Price per base unit (AP unit cost). Requires a positive quantity,
  /// which validation guarantees.
  Money get unitCost => totalPrice.dividedBy(totalQuantity.amount);

  @override
  bool operator ==(Object other) =>
      other is PurchaseLine &&
      other.id == id &&
      other.ingredientId == ingredientId &&
      other.packCount == packCount &&
      other.packSize.unit == packSize.unit &&
      other.packSize.amount == packSize.amount &&
      other.totalPrice == totalPrice;

  @override
  int get hashCode => Object.hash(
    id,
    ingredientId,
    packCount,
    packSize.unit,
    packSize.amount,
    totalPrice,
  );
}
