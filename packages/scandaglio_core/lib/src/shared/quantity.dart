import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

/// An exact amount in a [Unit]. Never backed by `double`.
///
/// Equality compares the amount converted to the base unit, so
/// `1 kg == 1000 g`.
@immutable
final class Quantity implements Comparable<Quantity> {
  /// Creates a quantity of [amount] [unit]s.
  const Quantity(this.amount, this.unit);

  /// Parses [amount] (dot decimal separator) in [unit].
  factory Quantity.parse(String amount, Unit unit) =>
      Quantity(Decimal.parse(amount), unit);

  /// Zero in the base unit of [dimension].
  factory Quantity.zero(Dimension dimension) =>
      Quantity(Decimal.zero, dimension.baseUnit);

  /// The numeric amount, expressed in [unit].
  final Decimal amount;

  /// The unit [amount] is expressed in.
  final Unit unit;

  /// The dimension of [unit].
  Dimension get dimension => unit.dimension;

  /// Amount expressed in the base unit of the dimension.
  Decimal get baseAmount => amount * unit.factorToBase;

  /// This quantity converted to the base unit.
  Quantity toBase() => Quantity(baseAmount, dimension.baseUnit);

  /// Whether this quantity can be converted to [target].
  bool canConvertTo(Unit target) => target.dimension == dimension;

  /// This quantity expressed in [target].
  ///
  /// Throws [ArgumentError] on dimension mismatch; validate with
  /// [canConvertTo] first.
  Quantity convertTo(Unit target) {
    _checkDimension(target.dimension);
    return Quantity(baseAmount.dividedBy(target.factorToBase), target);
  }

  /// Whether the amount is exactly zero.
  bool get isZero => amount == Decimal.zero;

  /// Whether the amount is strictly positive.
  bool get isPositive => amount.isPositive;

  /// Sum, expressed in the base unit.
  Quantity operator +(Quantity other) {
    _checkDimension(other.dimension);
    return Quantity(baseAmount + other.baseAmount, dimension.baseUnit);
  }

  /// Difference, expressed in the base unit.
  Quantity operator -(Quantity other) {
    _checkDimension(other.dimension);
    return Quantity(baseAmount - other.baseAmount, dimension.baseUnit);
  }

  /// Scales the quantity by [factor], keeping the unit.
  Quantity operator *(Decimal factor) => Quantity(amount * factor, unit);

  /// How many times [other] fits in this quantity (exact ratio).
  Decimal ratioTo(Quantity other) {
    _checkDimension(other.dimension);
    return baseAmount.dividedBy(other.baseAmount);
  }

  void _checkDimension(Dimension other) {
    if (other != dimension) {
      throw ArgumentError('Cannot combine $dimension with $other');
    }
  }

  @override
  int compareTo(Quantity other) {
    _checkDimension(other.dimension);
    return baseAmount.compareTo(other.baseAmount);
  }

  @override
  bool operator ==(Object other) =>
      other is Quantity &&
      other.dimension == dimension &&
      other.baseAmount == baseAmount;

  @override
  int get hashCode => Object.hash(dimension, baseAmount);

  @override
  String toString() => '$amount ${unit.code}';
}
