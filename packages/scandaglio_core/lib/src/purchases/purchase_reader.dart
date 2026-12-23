import 'package:scandaglio_core/src/purchases/purchase.dart';

/// Read access to purchases.
abstract interface class PurchaseReader {
  /// Emits the workspace's purchases, newest first, on every change.
  /// Deleted purchases are included only when [includeDeleted].
  Stream<List<Purchase>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  });

  /// One-shot snapshot of the workspace's purchases, newest first.
  Future<List<Purchase>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  });

  /// The purchase with [id] (deleted or not), or `null`.
  Future<Purchase?> findById(String id);
}
