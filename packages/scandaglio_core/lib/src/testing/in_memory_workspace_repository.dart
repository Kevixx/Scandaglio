import 'dart:async';

import 'package:scandaglio_core/src/workspace/workspace.dart';
import 'package:scandaglio_core/src/workspace/workspace_repository.dart';

/// In-memory [WorkspaceRepository] for unit and widget tests.
final class InMemoryWorkspaceRepository implements WorkspaceRepository {
  /// Creates an empty repository, optionally seeded with [initial].
  InMemoryWorkspaceRepository([Iterable<Workspace> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final Map<String, Workspace> _items = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Stream<Workspace?> watch(String id) {
    late final StreamController<Workspace?> controller;
    StreamSubscription<void>? subscription;
    controller = StreamController<Workspace?>(
      onListen: () {
        controller.add(_items[id]);
        subscription = _changes.stream.listen(
          (_) => controller.add(_items[id]),
          onDone: controller.close,
        );
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<Workspace?> findById(String id) async => _items[id];

  @override
  Future<Workspace?> findFirst() async {
    if (_items.isEmpty) return null;
    final sorted = _items.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sorted.first;
  }

  @override
  Future<void> save(Workspace workspace) async {
    _items[workspace.id] = workspace;
    if (!_changes.isClosed) _changes.add(null);
  }

  /// Releases the internal stream controller.
  Future<void> dispose() => _changes.close();
}
