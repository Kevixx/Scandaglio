import 'package:scandaglio_core/src/ingredients/ingredient.dart';

/// Read access to ingredients.
abstract interface class IngredientReader {
  /// Emits the workspace's ingredients sorted by name, on every change.
  /// Deleted ingredients are included only when [includeDeleted].
  Stream<List<Ingredient>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  });

  /// The ingredient with [id] (deleted or not), or `null`.
  Future<Ingredient?> findById(String id);
}
