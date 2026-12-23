import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Cost of one recipe line (for the whole recipe, all portions).
@immutable
final class LineCost {
  /// Creates a line cost.
  const LineCost({
    required this.recipeLineId,
    required this.ingredientId,
    required this.quantity,
    this.epUnitCost,
    this.cost,
    this.share,
  });

  /// The recipe line this cost belongs to.
  final String recipeLineId;

  /// The ingredient used.
  final String ingredientId;

  /// EP quantity of the line, in its original unit.
  final Quantity quantity;

  /// EP cost per base unit; `null` when the ingredient has no price.
  final Money? epUnitCost;

  /// Line cost; `null` when the ingredient has no price.
  final Money? cost;

  /// Share of the recipe subtotal; `null` when unknown or subtotal is 0.
  final Percentage? share;

  /// Whether a price was available for this line.
  bool get isPriced => cost != null;
}
