import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';

/// A percentage stored as an exact fraction (28 % → 0.28).
@immutable
final class Percentage implements Comparable<Percentage> {
  /// Creates a percentage from a [fraction] (0.28 for 28 %).
  const Percentage.fromFraction(this.fraction);

  /// Creates a percentage from a [percent] value (28 for 28 %).
  factory Percentage.fromPercent(Decimal percent) =>
      Percentage.fromFraction(percent.dividedBy(Decimal.fromInt(100)));

  /// Parses a percent value string, e.g. `'28'` or `'2.5'`.
  factory Percentage.parsePercent(String percent) =>
      Percentage.fromPercent(Decimal.parse(percent));

  /// 0 %.
  static final Percentage zero = Percentage.fromFraction(Decimal.zero);

  /// 100 %.
  static final Percentage hundred = Percentage.fromFraction(Decimal.one);

  /// The fraction (0.28 for 28 %).
  final Decimal fraction;

  /// The percent value (28 for 28 %).
  Decimal get percent => fraction * Decimal.fromInt(100);

  /// `100 % − this` (e.g. margin from food cost).
  Percentage get complement => Percentage.fromFraction(Decimal.one - fraction);

  /// Whether the value is strictly greater than 0 %.
  bool get isPositive => fraction.isPositive;

  /// Whether the value is strictly lower than 0 %.
  bool get isNegative => fraction.isNegative;

  /// Whether the value lies in the open-closed range (0 %, 100 %].
  bool get isWithinZeroExclusiveToHundred =>
      fraction.isPositive && fraction <= Decimal.one;

  /// Whether this percentage is strictly less than [other].
  bool operator <(Percentage other) => fraction < other.fraction;

  /// Whether this percentage is less than or equal to [other].
  bool operator <=(Percentage other) => fraction <= other.fraction;

  /// Whether this percentage is strictly greater than [other].
  bool operator >(Percentage other) => fraction > other.fraction;

  /// Whether this percentage is greater than or equal to [other].
  bool operator >=(Percentage other) => fraction >= other.fraction;

  @override
  int compareTo(Percentage other) => fraction.compareTo(other.fraction);

  @override
  bool operator ==(Object other) =>
      other is Percentage && other.fraction == fraction;

  @override
  int get hashCode => fraction.hashCode;

  @override
  String toString() => '$percent%';
}
