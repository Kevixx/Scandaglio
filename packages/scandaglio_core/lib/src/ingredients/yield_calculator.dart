import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/unit.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Pure `Decimal` conversions between a trim yield [Percentage] and a usable
/// amount expressed in the preselected unit of a reference quantity (US-102).
final class YieldCalculator {
  /// Creates a stateless yield calculator.
  const YieldCalculator();

  /// Computes a yield [Percentage] from [usableAmount] out of
  /// [referenceAmount].
  ///
  /// Both amounts must be strictly positive, and [usableAmount] must be less
  /// than or equal to [referenceAmount] (100 % maximum yield).
  Result<Percentage> percentageFromUsableAmount({
    required Decimal usableAmount,
    required Decimal referenceAmount,
  }) {
    if (!referenceAmount.isPositive ||
        !usableAmount.isPositive ||
        usableAmount > referenceAmount) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    return Ok(Percentage.fromFraction(usableAmount.dividedBy(referenceAmount)));
  }

  /// Returns the usable portion of [referenceAmount] for a given [yieldRate].
  Decimal usableAmountOf({
    required Decimal referenceAmount,
    required Percentage yieldRate,
  }) => referenceAmount * yieldRate.fraction;

  /// Picks the natural unit and reference amount for entering a usable weight,
  /// volume, or count per one [priceUnit] (`1 kg → 1000 g`, `1 l → 1000 ml`,
  /// `1 dz → 12 pc`, or `1` of the unit when already a base unit).
  ({Unit unit, Decimal referenceAmount}) referenceForUnit(Unit priceUnit) {
    final baseUnit = priceUnit.dimension.baseUnit;
    if (priceUnit != baseUnit) {
      return (unit: baseUnit, referenceAmount: priceUnit.factorToBase);
    }
    return (unit: priceUnit, referenceAmount: Decimal.one);
  }
}
