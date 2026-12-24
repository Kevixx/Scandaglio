import 'package:scandaglio_data/src/sync/sync_models.dart';

/// Exception thrown by [RemoteSyncGateway] implementations on transport or API
/// failures so sync orchestration can classify offline vs remote errors.
final class RemoteSyncException implements Exception {
  const RemoteSyncException(this.code, [this.message]);

  final SyncFailureCode code;
  final String? message;

  @override
  String toString() => 'RemoteSyncException($code, $message)';
}

/// Remote persistence & change-notification port for multi-device sync.
abstract interface class RemoteSyncGateway {
  /// Returns active workspaces visible to the authenticated user, ordered
  /// oldest-first so the primary workspace is deterministic across devices.
  Future<List<Map<String, Object?>>> listWorkspaces();

  /// Upserts [payload] in foreign-key-safe order into the remote database.
  Future<void> push(SyncPayload payload);

  /// Fetches all rows for [workspaceId] whose server watermark is strictly
  /// greater than [sinceServerUpdatedAt] (or all rows when `null`).
  Future<SyncPayload> pull({
    required String workspaceId,
    DateTime? sinceServerUpdatedAt,
  });

  /// Emits whenever another device modifies rows belonging to [workspaceId].
  Stream<void> watchWorkspaceChanges(String workspaceId);
}
