import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/purchases/purchase_line_input.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Validates a shopping list (US-201, US-202).
final class PurchaseValidator {
  /// Creates the validator.
  const PurchaseValidator();

  /// Returns every distinct problem found; empty when valid.
  List<ValidationCode> validate({
    required String currency,
    required List<PurchaseLineInput> lines,
    required Map<String, Ingredient> ingredientsById,
  }) {
    final codes = <ValidationCode>{};
    if (lines.isEmpty) codes.add(ValidationCode.linesRequired);
    for (final line in lines) {
      final ingredient = ingredientsById[line.ingredientId];
      if (ingredient == null) {
        codes.add(ValidationCode.unknownIngredient);
      } else if (line.packSize.dimension != ingredient.dimension) {
        codes.add(ValidationCode.unitDimensionMismatch);
      }
      if (!line.packCount.isPositive || !line.packSize.isPositive) {
        codes.add(ValidationCode.quantityNotPositive);
      }
      if (line.totalPrice.isNegative) codes.add(ValidationCode.priceNegative);
      if (line.totalPrice.currency != currency) {
        codes.add(ValidationCode.currencyMismatch);
      }
    }
    return codes.toList();
  }
}
