import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// User input for one recipe line, before ids are assigned.
@immutable
final class RecipeLineInput {
  /// Creates the input; pass [id] when editing an existing line.
  const RecipeLineInput({
    required this.ingredientId,
    required this.quantity,
    this.id,
  });

  /// Existing line id, or `null` for a new line.
  final String? id;

  /// The ingredient used.
  final String ingredientId;

  /// Edible-portion quantity for the whole recipe.
  final Quantity quantity;
}
