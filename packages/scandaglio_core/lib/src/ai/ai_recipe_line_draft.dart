import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

/// One suggested ingredient line inside a drafted AI recipe.
///
/// Uses exact [Quantity] and [Money] value objects (never `double`).
@immutable
final class AiRecipeLineDraft {
  /// Creates an [AiRecipeLineDraft].
  const AiRecipeLineDraft({
    required this.ingredientName,
    required this.quantity,
    this.unitPrice,
    this.priceUnit,
  });

  /// Display name of the ingredient (matched against pantry or auto-created).
  final String ingredientName;

  /// Usable (edible-portion) amount needed for the recipe batch.
  final Quantity quantity;

  /// Optional estimated wholesale price per [priceUnit].
  final Money? unitPrice;

  /// Unit that [unitPrice] refers to (e.g. `kg`, `l`, `pc`).
  final Unit? priceUnit;

  @override
  bool operator ==(Object other) =>
      other is AiRecipeLineDraft &&
      other.ingredientName == ingredientName &&
      other.quantity == quantity &&
      other.unitPrice == unitPrice &&
      other.priceUnit == priceUnit;

  @override
  int get hashCode =>
      Object.hash(ingredientName, quantity, unitPrice, priceUnit);
}
