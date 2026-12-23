import 'dart:async';

import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_repository.dart';

/// In-memory [IngredientRepository] for unit and widget tests.
final class InMemoryIngredientRepository implements IngredientRepository {
  /// Creates an empty repository, optionally seeded with [initial].
  InMemoryIngredientRepository([Iterable<Ingredient> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final Map<String, Ingredient> _items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Ingredient>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) {
    late final StreamController<List<Ingredient>> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<List<Ingredient>>(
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
  Future<Ingredient?> findById(String id) async => _items[id];

  @override
  Future<void> save(Ingredient ingredient) async {
    _items[ingredient.id] = ingredient;
    if (!_changes.isClosed) _changes.add(null);
  }

  List<Ingredient> _snapshot(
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
