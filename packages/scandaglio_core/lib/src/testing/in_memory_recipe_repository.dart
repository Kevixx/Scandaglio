import 'dart:async';

import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_repository.dart';

/// In-memory [RecipeRepository] for unit and widget tests.
final class InMemoryRecipeRepository implements RecipeRepository {
  /// Creates an empty repository, optionally seeded with [initial].
  InMemoryRecipeRepository([Iterable<Recipe> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final Map<String, Recipe> _items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Recipe>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) {
    late final StreamController<List<Recipe>> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<List<Recipe>>(
      onListen: () {
        controller.add(
          _snapshot(workspaceId, includeDeleted: includeDeleted),
        );
        subscription = _changes.stream.listen(
          (_) => controller.add(
            _snapshot(workspaceId, includeDeleted: includeDeleted),
          ),
          onDone: controller.close,
        );
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<List<Recipe>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async => _snapshot(workspaceId, includeDeleted: includeDeleted);

  @override
  Future<Recipe?> findById(String id) async => _items[id];

  @override
  Future<void> save(Recipe recipe) async {
    _items[recipe.id] = recipe;
    if (!_changes.isClosed) _changes.add(null);
  }

  List<Recipe> _snapshot(
    String workspaceId, {
    required bool includeDeleted,
  }) {
    final matching =
        _items.values
            .where(
              (item) =>
                  item.workspaceId == workspaceId &&
                  (includeDeleted || !item.isDeleted),
            )
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
    return List.unmodifiable(matching);
  }

  /// Releases the internal stream controller.
  Future<void> dispose() => _changes.close();
}
