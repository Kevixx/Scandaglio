import 'package:scandaglio_core/src/recipes/recipe.dart';

/// Write access to recipes.
abstract interface class RecipeWriter {
  /// Inserts or replaces [recipe] together with its lines.
  Future<void> save(Recipe recipe);
}
