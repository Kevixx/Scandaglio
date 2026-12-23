import 'package:scandaglio_core/src/workspace/workspace.dart';

/// Workspace persistence port, implemented by the data layer.
abstract interface class WorkspaceRepository {
  /// Emits the workspace with [id] on every change (`null` if missing).
  Stream<Workspace?> watch(String id);

  /// The workspace with [id], or `null`.
  Future<Workspace?> findById(String id);

  /// The oldest workspace, or `null` when none exists yet.
  Future<Workspace?> findFirst();

  /// Inserts or replaces [workspace].
  Future<void> save(Workspace workspace);
}
