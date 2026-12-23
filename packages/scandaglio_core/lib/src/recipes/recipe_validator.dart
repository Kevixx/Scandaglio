import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/recipes/recipe_line_input.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Validates recipe input (US-301, US-302, US-402).
final class RecipeValidator {
  /// Creates the validator.
  const RecipeValidator();

  /// Returns every distinct problem found; empty when valid.
  List<ValidationCode> validate({
    required String name,
    required Decimal portions,
    required List<RecipeLineInput> lines,
    required Map<String, Ingredient> ingredientsById,
    required String currency,
    Percentage? qFactor,
    Money? menuPrice,
  }) {
    final codes = <ValidationCode>{
      if (name.trim().isEmpty) ValidationCode.nameRequired,
      if (portions < Decimal.one) ValidationCode.portionsTooSmall,
      if (lines.isEmpty) ValidationCode.linesRequired,
      if (qFactor != null &&
          (qFactor.isNegative || qFactor > Percentage.hundred))
        ValidationCode.percentageOutOfRange,
      if (menuPrice != null && menuPrice.isNegative)
        ValidationCode.priceNegative,
      if (menuPrice != null && menuPrice.currency != currency)
        ValidationCode.currencyMismatch,
    };
    for (final line in lines) {
      final ingredient = ingredientsById[line.ingredientId];
      if (ingredient == null) {
        codes.add(ValidationCode.unknownIngredient);
      } else if (line.quantity.dimension != ingredient.dimension) {
        codes.add(ValidationCode.unitDimensionMismatch);
      }
      if (!line.quantity.isPositive) {
        codes.add(ValidationCode.quantityNotPositive);
      }
    }
    return codes.toList();
  }
}
