import 'package:scandaglio_core/src/ingredients/ingredient.dart';

/// Write access to ingredients.
abstract interface class IngredientWriter {
  /// Inserts or replaces [ingredient] (deleting is a save with
  /// `deletedAt`).
  Future<void> save(Ingredient ingredient);
}
