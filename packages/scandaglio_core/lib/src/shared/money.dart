import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';

/// An exact amount of money in an ISO 4217 [currency].
///
/// Full precision is kept through calculations; round only for display.
@immutable
final class Money implements Comparable<Money> {
  /// Creates [amount] of [currency].
  const Money(this.amount, this.currency);

  /// Parses [amount] (dot decimal separator) in [currency].
  factory Money.parse(String amount, String currency) =>
      Money(Decimal.parse(amount), currency);

  /// Zero of [currency].
  factory Money.zero(String currency) => Money(Decimal.zero, currency);

  /// The amount, at full precision.
  final Decimal amount;

  /// ISO 4217 currency code, e.g. `EUR`.
  final String currency;

  /// Whether the amount is exactly zero.
  bool get isZero => amount == Decimal.zero;

  /// Whether the amount is strictly negative.
  bool get isNegative => amount.isNegative;

  /// Whether the amount is strictly positive.
  bool get isPositive => amount.isPositive;

  /// Sum. Throws [ArgumentError] on currency mismatch.
  Money operator +(Money other) {
    _checkCurrency(other);
    return Money(amount + other.amount, currency);
  }

  /// Difference. Throws [ArgumentError] on currency mismatch.
  Money operator -(Money other) {
    _checkCurrency(other);
    return Money(amount - other.amount, currency);
  }

  /// Multiplies by a dimensionless [factor].
  Money operator *(Decimal factor) => Money(amount * factor, currency);

  /// Divides by a dimensionless, non-zero [divisor].
  Money dividedBy(Decimal divisor) =>
      Money(amount.dividedBy(divisor), currency);

  /// Ratio between this and [other] (e.g. cost ÷ price).
  Decimal ratioTo(Money other) {
    _checkCurrency(other);
    return amount.dividedBy(other.amount);
  }

  /// Rounded to [fractionDigits] (ties away from zero). Display only.
  Money rounded([int fractionDigits = 2]) =>
      Money(amount.round(scale: fractionDigits), currency);

  void _checkCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Currency mismatch: $currency vs ${other.currency}');
    }
  }

  @override
  int compareTo(Money other) {
    _checkCurrency(other);
    return amount.compareTo(other.amount);
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.currency == currency && other.amount == amount;

  @override
  int get hashCode => Object.hash(currency, amount);

  @override
  String toString() => '$amount $currency';
}
