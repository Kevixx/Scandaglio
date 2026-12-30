import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/costing/unit_price_calculator.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/save_ingredient.dart';
import 'package:scandaglio_core/src/purchases/purchase.dart';
import 'package:scandaglio_core/src/purchases/purchase_line_input.dart';
import 'package:scandaglio_core/src/purchases/save_purchase.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_line_input.dart';
import 'package:scandaglio_core/src/recipes/save_recipe.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/unit.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Updates a single ingredient line inside a [Recipe] together with that
/// ingredient's name, usable yield %, and AP unit price.
///
/// When the price changes and the ingredient is currently priced from purchase
/// history, the latest active purchase line's total price is updated in sync
/// while preserving pack counts and sizes so kitchen stock stays untouched.
final class UpdateRecipeLineAndIngredient {
  /// Creates the orchestrating use case.
  const UpdateRecipeLineAndIngredient({
    required SaveIngredient saveIngredient,
    required SavePurchase savePurchase,
    required SaveRecipe saveRecipe,
  }) : _saveIngredient = saveIngredient,
       _savePurchase = savePurchase,
       _saveRecipe = saveRecipe;

  final SaveIngredient _saveIngredient;
  final SavePurchase _savePurchase;
  final SaveRecipe _saveRecipe;

  /// Validates all inputs up front, updates the [Ingredient], optionally syncs
  /// the latest [Purchase] line price when [priceChanged] is `true`, and saves
  /// the updated [Recipe] line quantity.
  Future<Result<Recipe>> call({
    required Recipe recipe,
    required String recipeLineId,
    required Ingredient ingredient,
    required Map<String, Ingredient> ingredientsById,
    required List<Purchase> purchases,
    required String currency,
    required String name,
    required Quantity quantity,
    required Percentage yieldRate,
    required Unit priceUnit,
    required bool priceChanged,
    Money? unitPrice,
    Decimal? priceAmount,
  }) async {
    final lineExists = recipe.lines.any((l) => l.id == recipeLineId);
    if (!lineExists) {
      return Err(NotFoundFailure(recipeLineId));
    }

    final errors = _validate(
      name: name,
      quantity: quantity,
      yieldRate: yieldRate,
      unitPrice: unitPrice,
      priceAmount: priceAmount,
      priceUnit: priceUnit,
      ingredient: ingredient,
      currency: currency,
    );
    if (errors.isNotEmpty) return Err(ValidationFailure(errors));

    final newBaseUnitCost = _baseUnitCost(
      unitPrice: unitPrice,
      priceAmount: priceAmount,
      priceUnit: priceUnit,
      ingredient: ingredient,
    );
    final nextDefaultCost = priceChanged
        ? newBaseUnitCost
        : ingredient.defaultUnitCost;

    final ingredientResult = await _saveIngredient(
      id: ingredient.id,
      workspaceId: ingredient.workspaceId,
      name: name,
      category: ingredient.category,
      dimension: ingredient.dimension,
      yieldRate: yieldRate,
      defaultUnitCost: nextDefaultCost,
      currency: currency,
      densityGPerMl: ingredient.densityGPerMl,
      gramsPerPiece: ingredient.gramsPerPiece,
    );
    final Ingredient updatedIngredient;
    switch (ingredientResult) {
      case Ok<Ingredient>(:final value):
        updatedIngredient = value;
      case Err<Ingredient>(:final failure):
        return Err(failure);
    }

    final updatedById = Map<String, Ingredient>.of(ingredientsById)
      ..[updatedIngredient.id] = updatedIngredient;

    if (priceChanged && newBaseUnitCost != null) {
      final latestPurchase = _latestPurchaseFor(purchases, ingredient.id);
      if (latestPurchase != null) {
        final targetLineIndex = latestPurchase.lines.lastIndexWhere(
          (l) => l.ingredientId == ingredient.id,
        );
        final updatedLines = <PurchaseLineInput>[];
        for (var i = 0; i < latestPurchase.lines.length; i++) {
          final line = latestPurchase.lines[i];
          var totalPrice = line.totalPrice;
          if (i == targetLineIndex) {
            final baseQty = updatedIngredient.acceptsUnit(line.packSize.unit)
                ? updatedIngredient.toBaseQuantity(line.totalQuantity)
                : line.totalQuantity;
            totalPrice = newBaseUnitCost * baseQty.amount;
          }
          updatedLines.add(
            PurchaseLineInput(
              id: line.id,
              ingredientId: line.ingredientId,
              packCount: line.packCount,
              packSize: line.packSize,
              totalPrice: totalPrice,
            ),
          );
        }
        final purchaseResult = await _savePurchase(
          id: latestPurchase.id,
          workspaceId: latestPurchase.workspaceId,
          currency: currency,
          purchasedAt: latestPurchase.purchasedAt,
          supplier: latestPurchase.supplier,
          note: latestPurchase.note,
          lines: updatedLines,
          ingredientsById: updatedById,
        );
        if (purchaseResult case Err<Purchase>(:final failure)) {
          return Err(failure);
        }
      }
    }

    final updatedRecipeLines = [
      for (final line in recipe.lines)
        RecipeLineInput(
          id: line.id,
          ingredientId: line.ingredientId,
          quantity: line.id == recipeLineId ? quantity : line.quantity,
        ),
    ];

    return _saveRecipe(
      id: recipe.id,
      workspaceId: recipe.workspaceId,
      currency: currency,
      name: recipe.name,
      portions: recipe.portions,
      qFactor: recipe.qFactor,
      targetFoodCost: recipe.targetFoodCost,
      menuPrice: recipe.menuPrice,
      notes: recipe.notes,
      lines: updatedRecipeLines,
      ingredientsById: updatedById,
    );
  }

  List<ValidationCode> _validate({
    required String name,
    required Quantity quantity,
    required Percentage yieldRate,
    required Money? unitPrice,
    required Decimal? priceAmount,
    required Unit priceUnit,
    required Ingredient ingredient,
    required String currency,
  }) {
    final codes = <ValidationCode>{
      if (name.trim().isEmpty) ValidationCode.nameRequired,
      if (!quantity.isPositive) ValidationCode.quantityNotPositive,
      if (!ingredient.acceptsUnit(quantity.unit))
        ValidationCode.unitDimensionMismatch,
      if (!yieldRate.isPositive || yieldRate > Percentage.hundred)
        ValidationCode.percentageOutOfRange,
    };
    if (unitPrice != null) {
      if (unitPrice.isNegative) codes.add(ValidationCode.priceNegative);
      if (unitPrice.currency != currency) {
        codes.add(ValidationCode.currencyMismatch);
      }
      if (!ingredient.acceptsUnit(priceUnit)) {
        codes.add(ValidationCode.unitDimensionMismatch);
      }
      if (priceAmount != null && priceAmount <= Decimal.zero) {
        codes.add(ValidationCode.quantityNotPositive);
      }
    }
    return codes.toList();
  }

  Money? _baseUnitCost({
    required Money? unitPrice,
    required Decimal? priceAmount,
    required Unit priceUnit,
    required Ingredient ingredient,
  }) {
    if (unitPrice == null) return null;
    return const UnitPriceCalculator().toBaseUnitCostFromAmount(
      price: unitPrice,
      amount: priceAmount,
      unit: priceUnit,
      ingredient: ingredient,
    );
  }

  Purchase? _latestPurchaseFor(List<Purchase> purchases, String ingredientId) {
    Purchase? latest;
    for (final purchase in purchases) {
      if (purchase.isDeleted) continue;
      final matches = purchase.lines.any((l) => l.ingredientId == ingredientId);
      if (!matches) continue;
      if (latest == null ||
          !purchase.purchasedAt.isBefore(latest.purchasedAt)) {
        latest = purchase;
      }
    }
    return latest;
  }
}
