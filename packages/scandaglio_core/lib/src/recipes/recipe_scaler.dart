import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Scales recipe quantities to a target number of portions (US-303).
final class RecipeScaler {
  /// Creates the scaler.
  const RecipeScaler();

  /// Quantity of each line (by line id) needed for [portions] portions,
  /// expressed in the line's original unit.
  Map<String, Quantity> scale(Recipe recipe, Decimal portions) {
    final factor = portions.dividedBy(recipe.portions);
    return {for (final line in recipe.lines) line.id: line.quantity * factor};
  }
}
