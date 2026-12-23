import 'dart:async';

import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/purchases/purchase_repository.dart';

/// In-memory [PurchaseRepository] for unit and widget tests.
final class InMemoryPurchaseRepository implements PurchaseRepository {
  /// Creates an empty repository, optionally seeded with [initial].
  InMemoryPurchaseRepository([Iterable<Purchase> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final Map<String, Purchase> _items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Purchase>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) {
    late final StreamController<List<Purchase>> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<List<Purchase>>(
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
  Future<List<Purchase>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async => _snapshot(workspaceId, includeDeleted: includeDeleted);

  @override
  Future<Purchase?> findById(String id) async => _items[id];

  @override
  Future<void> save(Purchase purchase) async {
    _items[purchase.id] = purchase;
    if (!_changes.isClosed) _changes.add(null);
  }

  List<Purchase> _snapshot(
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
          ..sort((a, b) {
            final byDate = b.purchasedAt.compareTo(a.purchasedAt);
            return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
          });
    return List.unmodifiable(matching);
  }

  /// Releases the internal stream controller.
  Future<void> dispose() => _changes.close();
}
