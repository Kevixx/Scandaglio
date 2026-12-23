import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/purchases/purchase_line.dart';
import 'package:scandaglio_core/src/purchases/purchase_line_input.dart';
import 'package:scandaglio_core/src/purchases/purchase_repository.dart';
import 'package:scandaglio_core/src/purchases/purchase_validator.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/id_generator.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Creates or updates a shopping list with its priced lines (US-201).
final class SavePurchase {
  /// Creates the use case.
  const SavePurchase({
    required PurchaseRepository repository,
    required Clock clock,
    required IdGenerator ids,
    PurchaseValidator validator = const PurchaseValidator(),
  }) : _repository = repository,
       _clock = clock,
       _ids = ids,
       _validator = validator;

  final PurchaseRepository _repository;
  final Clock _clock;
  final IdGenerator _ids;
  final PurchaseValidator _validator;

  /// Saves the purchase; pass [id] to update an existing one.
  Future<Result<Purchase>> call({
    required String workspaceId,
    required String currency,
    required DateTime purchasedAt,
    required List<PurchaseLineInput> lines,
    required Map<String, Ingredient> ingredientsById,
    String supplier = '',
    String note = '',
    String? id,
  }) async {
    final codes = _validator.validate(
      currency: currency,
      lines: lines,
      ingredientsById: ingredientsById,
    );
    if (codes.isNotEmpty) return Err(ValidationFailure(codes));

    final now = _clock.nowUtc();
    var createdAt = now;
    if (id != null) {
      final existing = await _repository.findById(id);
      if (existing == null) return Err(NotFoundFailure(id));
      createdAt = existing.createdAt;
    }
    final purchase = Purchase(
      id: id ?? _ids.newId(),
      workspaceId: workspaceId,
      purchasedAt: purchasedAt.toUtc(),
      currency: currency,
      supplier: supplier.trim(),
      note: note.trim(),
      lines: [
        for (final line in lines)
          PurchaseLine(
            id: line.id ?? _ids.newId(),
            ingredientId: line.ingredientId,
            packCount: line.packCount,
            packSize: line.packSize,
            totalPrice: line.totalPrice,
          ),
      ],
      createdAt: createdAt,
      updatedAt: now,
    );
    await _repository.save(purchase);
    return Ok(purchase);
  }
}
