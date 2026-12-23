import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

/// Input line for saving a recipe directly from the food-cost calculator,
/// where ingredients may be typed by name (auto-created if new) and priced
/// inline without creating a separate purchase.
@immutable
final class QuickRecipeLineInput {
  /// Creates a quick recipe line input.
  const QuickRecipeLineInput({
    required this.ingredientName,
    required this.quantity,
    this.id,
    this.ingredientId,
    this.unitPrice,
    this.priceUnit,
  });

  /// Existing recipe line id when editing; `null` for a new line.
  final String? id;

  /// Optional existing ingredient id if picked from existing pantry items.
  final String? ingredientId;

  /// Ingredient display name (matched case-insensitively or auto-created).
  final String ingredientName;

  /// Usable (EP) quantity needed for the recipe.
  final Quantity quantity;

  /// Optional price per 1 [priceUnit] (e.g. `€18.00` per `kg`).
  final Money? unitPrice;

  /// Unit that [unitPrice] refers to (defaults to [quantity]'s unit when
  /// omitted).
  final Unit? priceUnit;
}
