import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/purchases/purchase_repository.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Deletes (soft-deletes) a purchase; its stock and prices stop counting.
final class DeletePurchase {
  /// Creates the use case.
  const DeletePurchase({
    required PurchaseRepository repository,
    required Clock clock,
  }) : _repository = repository,
       _clock = clock;

  final PurchaseRepository _repository;
  final Clock _clock;

  /// Deletes the purchase with [id].
  Future<Result<Purchase>> call(String id) async {
    final existing = await _repository.findById(id);
    if (existing == null) return Err(NotFoundFailure(id));
    final deleted = existing.markDeleted(_clock.nowUtc());
    await _repository.save(deleted);
    return Ok(deleted);
  }
}
