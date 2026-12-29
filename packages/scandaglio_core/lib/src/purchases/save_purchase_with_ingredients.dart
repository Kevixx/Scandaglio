import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/save_ingredient.dart';
import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/purchases/purchase_line_input.dart';
import 'package:scandaglio_core/src/purchases/quick_purchase_line_input.dart';
import 'package:scandaglio_core/src/purchases/save_purchase.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Saves a purchase from unified autocomplete rows, automatically creating any
/// newly typed ingredients in the pantry before saving the purchase (US-201).
final class SavePurchaseWithIngredients {
  /// Creates the orchestrating use case.
  const SavePurchaseWithIngredients({
    required SaveIngredient saveIngredient,
    required SavePurchase savePurchase,
  }) : _saveIngredient = saveIngredient,
       _savePurchase = savePurchase;

  final SaveIngredient _saveIngredient;
  final SavePurchase _savePurchase;

  /// Validates every line first (preventing partial writes), resolves or
  /// auto-creates ingredients for [lines], then saves the purchase.
  Future<Result<Purchase>> call({
    required String workspaceId,
    required String currency,
    required DateTime purchasedAt,
    required List<QuickPurchaseLineInput> lines,
    required Map<String, Ingredient> existingIngredientsById,
    String supplier = '',
    String note = '',
    String? id,
  }) async {
    final byId = Map<String, Ingredient>.of(existingIngredientsById);
    final byLowerName = <String, Ingredient>{
      for (final ing in byId.values)
        if (!ing.isDeleted) ing.name.trim().toLowerCase(): ing,
    };

    final preErrors = _validateAll(
      currency: currency,
      lines: lines,
      byId: byId,
      byLowerName: byLowerName,
    );
    if (preErrors.isNotEmpty) return Err(ValidationFailure(preErrors));

    final resolvedLines = <PurchaseLineInput>[];
    for (final line in lines) {
      final trimmedName = line.ingredientName.trim();
      final existing = _findExisting(line, trimmedName, byId, byLowerName);

      final Ingredient ingredient;
      if (existing == null) {
        final created = (await _saveIngredient(
          workspaceId: workspaceId,
          name: trimmedName,
          dimension: line.packSize.dimension,
          yieldRate: Percentage.hundred,
          currency: currency,
        )).valueOrNull!; // Pre-validated above.
        ingredient = created;
        byId[ingredient.id] = ingredient;
        byLowerName[trimmedName.toLowerCase()] = ingredient;
      } else {
        ingredient = existing;
      }

      resolvedLines.add(
        PurchaseLineInput(
          id: line.id,
          ingredientId: ingredient.id,
          packCount: line.packCount,
          packSize: line.packSize,
          totalPrice: line.totalPrice,
        ),
      );
    }

    return _savePurchase(
      id: id,
      workspaceId: workspaceId,
      currency: currency,
      purchasedAt: purchasedAt,
      supplier: supplier,
      note: note,
      lines: resolvedLines,
      ingredientsById: byId,
    );
  }

  List<ValidationCode> _validateAll({
    required String currency,
    required List<QuickPurchaseLineInput> lines,
    required Map<String, Ingredient> byId,
    required Map<String, Ingredient> byLowerName,
  }) {
    final codes = <ValidationCode>{
      if (lines.isEmpty) ValidationCode.linesRequired,
    };

    final pendingDimensions = <String, Dimension>{};
    for (final line in lines) {
      final trimmedName = line.ingredientName.trim();
      if (trimmedName.isEmpty) {
        codes.add(ValidationCode.unknownIngredient);
      } else {
        final existing = _findExisting(line, trimmedName, byId, byLowerName);
        if (existing != null) {
          if (!existing.acceptsUnit(line.packSize.unit)) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
        } else {
          final lower = trimmedName.toLowerCase();
          final expectedDim = pendingDimensions.putIfAbsent(
            lower,
            () => line.packSize.dimension,
          );
          if (line.packSize.dimension != expectedDim) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
        }
      }
      if (line.packCount <= Decimal.zero || !line.packSize.isPositive) {
        codes.add(ValidationCode.quantityNotPositive);
      }
      if (line.totalPrice.isNegative) {
        codes.add(ValidationCode.priceNegative);
      }
      if (line.totalPrice.currency != currency) {
        codes.add(ValidationCode.currencyMismatch);
      }
    }
    return codes.toList(growable: false);
  }

  Ingredient? _findExisting(
    QuickPurchaseLineInput line,
    String trimmedName,
    Map<String, Ingredient> byId,
    Map<String, Ingredient> byLowerName,
  ) {
    final id = line.ingredientId;
    if (id != null) {
      final byIdMatch = byId[id];
      if (byIdMatch != null &&
          byIdMatch.name.trim().toLowerCase() == trimmedName.toLowerCase()) {
        return byIdMatch;
      }
    }
    return byLowerName[trimmedName.toLowerCase()];
  }
}
