import 'package:scandaglio_core/src/recipes/recipe.dart';

/// Read access to recipes.
abstract interface class RecipeReader {
  /// Emits the workspace's recipes sorted by name, on every change.
  /// Deleted recipes are included only when [includeDeleted].
  Stream<List<Recipe>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  });

  /// One-shot snapshot of the workspace's recipes sorted by name.
  Future<List<Recipe>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  });

  /// The recipe with [id] (deleted or not), or `null`.
  Future<Recipe?> findById(String id);
}
