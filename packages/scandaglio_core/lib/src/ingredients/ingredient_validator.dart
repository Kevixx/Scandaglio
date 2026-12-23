import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Validates ingredient input (US-101, US-102, US-104).
final class IngredientValidator {
  /// Creates the validator.
  const IngredientValidator();

  /// Returns every problem found; empty when valid.
  List<ValidationCode> validate({
    required String name,
    required Dimension dimension,
    required Percentage yieldRate,
    Money? defaultUnitCost,
    String? currency,
    Decimal? densityGPerMl,
    Decimal? gramsPerPiece,
  }) => [
    if (name.trim().isEmpty) ValidationCode.nameRequired,
    if (!yieldRate.isWithinZeroExclusiveToHundred)
      ValidationCode.yieldOutOfRange,
    if (defaultUnitCost != null && defaultUnitCost.isNegative)
      ValidationCode.priceNegative,
    if (defaultUnitCost != null &&
        currency != null &&
        defaultUnitCost.currency != currency)
      ValidationCode.currencyMismatch,
    if ((densityGPerMl != null && !densityGPerMl.isPositive) ||
        (gramsPerPiece != null && !gramsPerPiece.isPositive))
      ValidationCode.conversionFactorNotPositive,
  ];
}
