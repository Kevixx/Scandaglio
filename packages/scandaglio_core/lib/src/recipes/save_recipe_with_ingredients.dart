import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/save_ingredient.dart';
import 'package:scandaglio_core/src/recipes/quick_recipe_line_input.dart';
import 'package:scandaglio_core/src/recipes/recipe.dart';
import 'package:scandaglio_core/src/recipes/recipe_line_input.dart';
import 'package:scandaglio_core/src/recipes/save_recipe.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/unit.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Saves a recipe from direct food-cost calculator rows, automatically
/// creating any newly typed ingredients (and persisting their inline unit
/// prices) before saving the recipe.
final class SaveRecipeWithIngredients {
  /// Creates the orchestrating use case.
  const SaveRecipeWithIngredients({
    required SaveIngredient saveIngredient,
    required SaveRecipe saveRecipe,
  }) : _saveIngredient = saveIngredient,
       _saveRecipe = saveRecipe;

  final SaveIngredient _saveIngredient;
  final SaveRecipe _saveRecipe;

  /// Validates everything first (avoiding partial writes), resolves or
  /// auto-creates ingredients for [lines], then saves the recipe.
  Future<Result<Recipe>> call({
    required String workspaceId,
    required String currency,
    required String name,
    required Decimal portions,
    required List<QuickRecipeLineInput> lines,
    required Map<String, Ingredient> existingIngredientsById,
    Percentage? qFactor,
    Percentage? targetFoodCost,
    Money? menuPrice,
    String notes = '',
    String? id,
  }) async {
    final byId = Map<String, Ingredient>.of(existingIngredientsById);
    final byLowerName = <String, Ingredient>{
      for (final ing in byId.values)
        if (!ing.isDeleted) ing.name.trim().toLowerCase(): ing,
    };

    final preErrors = _validateAll(
      name: name,
      portions: portions,
      lines: lines,
      currency: currency,
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
      byId: byId,
      byLowerName: byLowerName,
    );
    if (preErrors.isNotEmpty) return Err(ValidationFailure(preErrors));

    final resolvedLines = <RecipeLineInput>[];
    for (final line in lines) {
      final trimmedName = line.ingredientName.trim();
      final existing = _findExisting(line, trimmedName, byId, byLowerName);
      final targetDim = existing?.dimension ?? line.quantity.dimension;
      final baseUnitCost = _computeBaseUnitCost(
        unitPrice: line.unitPrice,
        priceUnit: line.priceUnit ?? line.quantity.unit,
        existing: existing,
        targetDimension: targetDim,
      );

      final Ingredient ingredient;
      if (existing == null) {
        final created = (await _saveIngredient(
          workspaceId: workspaceId,
          name: trimmedName,
          dimension: line.quantity.dimension,
          yieldRate: Percentage.hundred,
          defaultUnitCost: baseUnitCost,
          currency: currency,
        )).valueOrNull!; // Pre-validated above.
        ingredient = created;
        byId[ingredient.id] = ingredient;
        byLowerName[trimmedName.toLowerCase()] = ingredient;
      } else {
        if (baseUnitCost != null && baseUnitCost != existing.defaultUnitCost) {
          final updated = (await _saveIngredient(
            id: existing.id,
            workspaceId: existing.workspaceId,
            name: existing.name,
            category: existing.category,
            dimension: existing.dimension,
            yieldRate: existing.yieldRate,
            defaultUnitCost: baseUnitCost,
            currency: currency,
            densityGPerMl: existing.densityGPerMl,
            gramsPerPiece: existing.gramsPerPiece,
          )).valueOrNull;
          if (updated != null) {
            byId[updated.id] = updated;
            byLowerName[updated.name.trim().toLowerCase()] = updated;
          }
        }
        ingredient = byId[existing.id]!; // Present in byId.
      }

      resolvedLines.add(
        RecipeLineInput(
          id: line.id,
          ingredientId: ingredient.id,
          quantity: line.quantity,
        ),
      );
    }

    return _saveRecipe(
      id: id,
      workspaceId: workspaceId,
      currency: currency,
      name: name,
      portions: portions,
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
      notes: notes,
      lines: resolvedLines,
      ingredientsById: byId,
    );
  }

  List<ValidationCode> _validateAll({
    required String name,
    required Decimal portions,
    required List<QuickRecipeLineInput> lines,
    required String currency,
    required Percentage? qFactor,
    required Percentage? targetFoodCost,
    required Money? menuPrice,
    required Map<String, Ingredient> byId,
    required Map<String, Ingredient> byLowerName,
  }) {
    final codes = <ValidationCode>{
      if (name.trim().isEmpty) ValidationCode.nameRequired,
      if (portions < Decimal.one) ValidationCode.portionsTooSmall,
      if (lines.isEmpty) ValidationCode.linesRequired,
      if (qFactor != null &&
          (qFactor.isNegative || qFactor > Percentage.hundred))
        ValidationCode.percentageOutOfRange,
      if (targetFoodCost != null &&
          (!targetFoodCost.isPositive || targetFoodCost >= Percentage.hundred))
        ValidationCode.percentageOutOfRange,
      if (menuPrice != null && menuPrice.isNegative)
        ValidationCode.priceNegative,
      if (menuPrice != null && menuPrice.currency != currency)
        ValidationCode.currencyMismatch,
    };

    final pendingDimensions = <String, Dimension>{};
    for (final line in lines) {
      final trimmedName = line.ingredientName.trim();
      if (trimmedName.isEmpty) {
        codes.add(ValidationCode.unknownIngredient);
      } else {
        final existing = _findExisting(line, trimmedName, byId, byLowerName);
        if (existing != null) {
          if (!existing.acceptsUnit(line.quantity.unit)) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
          if (line.unitPrice != null &&
              line.priceUnit != null &&
              !existing.acceptsUnit(line.priceUnit!)) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
        } else {
          final lower = trimmedName.toLowerCase();
          final expectedDim = pendingDimensions.putIfAbsent(
            lower,
            () => line.quantity.dimension,
          );
          if (line.quantity.dimension != expectedDim) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
          if (line.unitPrice != null &&
              line.priceUnit != null &&
              line.priceUnit!.dimension != expectedDim) {
            codes.add(ValidationCode.unitDimensionMismatch);
          }
        }
      }
      if (!line.quantity.isPositive) {
        codes.add(ValidationCode.quantityNotPositive);
      }
      final price = line.unitPrice;
      if (price != null) {
        if (price.isNegative) codes.add(ValidationCode.priceNegative);
        if (price.currency != currency) {
          codes.add(ValidationCode.currencyMismatch);
        }
      }
    }
    return codes.toList();
  }

  Ingredient? _findExisting(
    QuickRecipeLineInput line,
    String trimmedName,
    Map<String, Ingredient> byId,
    Map<String, Ingredient> byLowerName,
  ) {
    final id = line.ingredientId;
    if (id != null) {
      final byKey = byId[id];
      if (byKey != null &&
          byKey.name.trim().toLowerCase() == trimmedName.toLowerCase()) {
        return byKey;
      }
    }
    return byLowerName[trimmedName.toLowerCase()];
  }

  Money? _computeBaseUnitCost({
    required Money? unitPrice,
    required Unit priceUnit,
    required Ingredient? existing,
    required Dimension targetDimension,
  }) {
    if (unitPrice == null) return null;
    if (existing != null && existing.acceptsUnit(priceUnit)) {
      final onePriceUnitInBase = existing.toBaseQuantity(
        Quantity(Decimal.one, priceUnit),
      );
      return unitPrice.dividedBy(onePriceUnitInBase.amount);
    }
    return unitPrice.dividedBy(priceUnit.factorToBase);
  }
}
