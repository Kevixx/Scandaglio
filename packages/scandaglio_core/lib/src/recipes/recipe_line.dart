import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// One recipe line: an edible-portion (EP) [quantity] of an ingredient.
@immutable
final class RecipeLine {
  /// Creates a recipe line.
  const RecipeLine({
    required this.id,
    required this.ingredientId,
    required this.quantity,
  });

  /// UUID v7.
  final String id;

  /// The ingredient used.
  final String ingredientId;

  /// Edible-portion quantity for the whole recipe (all portions).
  final Quantity quantity;

  @override
  bool operator ==(Object other) =>
      other is RecipeLine &&
      other.id == id &&
      other.ingredientId == ingredientId &&
      other.quantity.unit == quantity.unit &&
      other.quantity.amount == quantity.amount;

  @override
  int get hashCode =>
      Object.hash(id, ingredientId, quantity.unit, quantity.amount);
}
