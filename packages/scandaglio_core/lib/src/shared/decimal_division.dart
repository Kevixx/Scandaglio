import 'package:decimal/decimal.dart';

/// Fractional digits kept when a division does not terminate
/// (e.g. 1 / 3). High enough that display rounding is never affected.
const int kDivisionScale = 20;

/// Safe division helpers for [Decimal].
extension DecimalDivision on Decimal {
  /// Divides by [divisor], keeping [kDivisionScale] digits for
  /// non-terminating results.
  ///
  /// Throws [ArgumentError] when [divisor] is zero: callers must validate
  /// input first, so a zero here is a programmer error.
  Decimal dividedBy(Decimal divisor) {
    if (divisor == Decimal.zero) {
      throw ArgumentError.value(divisor, 'divisor', 'must not be zero');
    }
    return (this / divisor).toDecimal(
      scaleOnInfinitePrecision: kDivisionScale,
    );
  }

  /// Whether this value is strictly greater than zero.
  bool get isPositive => this > Decimal.zero;

  /// Whether this value is strictly lower than zero.
  bool get isNegative => this < Decimal.zero;
}
