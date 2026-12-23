import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Validates ingredient input (US-101, US-102).
final class IngredientValidator {
  /// Creates the validator.
  const IngredientValidator();

  /// Returns every problem found; empty when valid.
  List<ValidationCode> validate({
    required String name,
    required Dimension dimension,
    required Percentage yieldRate,
  }) => [
    if (name.trim().isEmpty) ValidationCode.nameRequired,
    if (!yieldRate.isWithinZeroExclusiveToHundred)
      ValidationCode.yieldOutOfRange,
  ];
}
