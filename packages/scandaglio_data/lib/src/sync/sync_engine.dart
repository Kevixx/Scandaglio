import 'dart:async';

import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/daos/sync_dao.dart';
import 'package:scandaglio_data/src/sync/cloud_auth_gateway.dart';
import 'package:scandaglio_data/src/sync/remote_sync_gateway.dart';
import 'package:scandaglio_data/src/sync/sync_models.dart';

/// Pure-Dart offline-first bidirectional delta sync engine (US-802 / US-803).
///
/// Coordinates local Drift checkpoints ([SyncDao]), authentication
/// ([CloudAuthGateway]), and remote persistence ([RemoteSyncGateway]).
/// Concurrent sync calls coalesce into a single in-flight cycle.
final class SyncEngine {
  SyncEngine({
    required SyncDao syncDao,
    required CloudAuthGateway auth,
    required RemoteSyncGateway remote,
    required Clock clock,
  }) : _syncDao = syncDao,
       _auth = auth,
       _remote = remote,
       _clock = clock;

  final SyncDao _syncDao;
  final CloudAuthGateway _auth;
  final RemoteSyncGateway _remote;
  final Clock _clock;

  Future<SyncOutcome>? _inFlight;

  /// Runs a full push → pull delta synchronization cycle for the authenticated
  /// user, reconciling local and cloud workspaces on first sign-in.
  Future<SyncOutcome> syncNow({required String localWorkspaceId}) {
    final running = _inFlight;
    if (running != null) return running;
    final future = _runGuarded(localWorkspaceId: localWorkspaceId);
    _inFlight = future;
    return future;
  }

  Future<SyncOutcome> _runGuarded({required String localWorkspaceId}) async {
    try {
      return await _runSync(localWorkspaceId: localWorkspaceId);
    } finally {
      _inFlight = null;
    }
  }

  /// Clears sync cursors on sign-out without deleting local restaurant data.
  Future<void> resetLocalSyncState() => _syncDao.clearState();

  /// Subscribes to live remote changes for [workspaceId].
  Stream<void> watchRemoteChanges(String workspaceId) =>
      _remote.watchWorkspaceChanges(workspaceId);

  Future<SyncOutcome> _runSync({required String localWorkspaceId}) async {
    if (_auth.currentUser == null) {
      throw const RemoteSyncException(SyncFailureCode.unauthenticated);
    }

    final existingState = await _syncDao.readState();
    var targetWorkspaceId = existingState?.activeWorkspaceId;
    var lastPulledAt = _parseNullableUtc(existingState?.lastPulledAt);
    var lastPushedAt = _parseNullableUtc(existingState?.lastPushedAt);
    var workspaceSwitched = false;

    // First sync on this device: link to the user's existing cloud workspace
    // (preserving any offline local work by re-homing it), or adopt the local
    // workspace as the initial cloud workspace if the account is brand new.
    if (targetWorkspaceId == null) {
      final cloudWorkspaces = await _remote.listWorkspaces();
      if (cloudWorkspaces.isNotEmpty) {
        final primary = cloudWorkspaces.first;
        final cloudId = primary['id']! as String;
        await _syncDao.adoptCloudWorkspace(
          fromWorkspaceId: localWorkspaceId,
          cloudWorkspaceMap: primary,
          now: _clock.nowUtc(),
        );
        targetWorkspaceId = cloudId;
        workspaceSwitched = cloudId != localWorkspaceId;
        lastPulledAt = null;
        lastPushedAt = null;
      } else {
        targetWorkspaceId = localWorkspaceId;
        lastPulledAt = null;
        lastPushedAt = null;
      }
    }

    // 1. Push local rows modified strictly after lastPushedAt.
    final outbound = await _syncDao.exportDelta(
      targetWorkspaceId,
      updatedAfter: lastPushedAt,
    );
    var nextLastPushedAt = lastPushedAt;
    if (!outbound.isEmpty) {
      await _remote.push(outbound);
      nextLastPushedAt = _maxUpdatedAt(outbound, fallback: lastPushedAt);
    }

    // 2. Pull remote rows changed since last server_updated_at watermark.
    final inbound = await _remote.pull(
      workspaceId: targetWorkspaceId,
      sinceServerUpdatedAt: lastPulledAt,
    );
    final pulledCount = inbound.isEmpty
        ? 0
        : await _syncDao.applyRemoteDelta(inbound);

    // Advance lastPushedAt past pulled rows so freshly pulled data from another
    // device is not echoed back on the very next push.
    if (!inbound.isEmpty) {
      nextLastPushedAt = _maxUpdatedAt(inbound, fallback: nextLastPushedAt);
    }

    final nextLastPulledAt =
        inbound.maxServerUpdatedAt != null &&
            (lastPulledAt == null ||
                inbound.maxServerUpdatedAt!.isAfter(lastPulledAt))
        ? inbound.maxServerUpdatedAt
        : lastPulledAt;

    final syncedAt = _clock.nowUtc();
    await _syncDao.saveState(
      activeWorkspaceId: targetWorkspaceId,
      lastPulledAt: nextLastPulledAt,
      lastPushedAt: nextLastPushedAt,
      lastSyncedAt: syncedAt,
    );

    return SyncOutcome(
      workspaceId: targetWorkspaceId,
      pushedCount: outbound.totalRowCount,
      pulledCount: pulledCount,
      workspaceSwitched: workspaceSwitched,
      syncedAt: syncedAt,
    );
  }

  static DateTime? _parseNullableUtc(String? iso) =>
      iso == null ? null : DateTime.parse(iso).toUtc();

  static DateTime? _maxUpdatedAt(
    SyncPayload payload, {
    required DateTime? fallback,
  }) {
    var best = fallback;
    void scan(List<Map<String, Object?>> rows) {
      for (final row in rows) {
        final raw = row['updated_at'];
        if (raw is String) {
          final parsed = DateTime.parse(raw).toUtc();
          if (best == null || parsed.isAfter(best!)) {
            best = parsed;
          }
        }
      }
    }

    scan(payload.workspaces);
    scan(payload.ingredients);
    scan(payload.purchases);
    scan(payload.purchaseLines);
    scan(payload.recipes);
    scan(payload.recipeLines);
    return best;
  }
}
