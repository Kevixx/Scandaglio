import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Remaining stock (or shortage) of an ingredient after producing a chosen
/// number of portions (US-502).
@immutable
final class IngredientLeftover {
  /// Creates a leftover entry.
  const IngredientLeftover({
    required this.ingredientId,
    required this.availableEp,
    required this.requiredEp,
    required this.remainingEp,
  });

  /// The ingredient evaluated.
  final String ingredientId;

  /// Edible-portion quantity available before production, in base units.
  final Quantity availableEp;

  /// Edible-portion quantity needed for the requested portions, in base
  /// units.
  final Quantity requiredEp;

  /// `availableEp − requiredEp`, in base units. Negative means shortage.
  final Quantity remainingEp;

  /// Whether available stock is not enough for the requested portions.
  bool get isShortage =>
      remainingEp.amount <
      Quantity.zero(
        remainingEp.dimension,
      ).amount;

  /// Positive amount missing when [isShortage], otherwise zero.
  Quantity get shortageEp => isShortage
      ? Quantity(-remainingEp.amount, remainingEp.unit)
      : Quantity.zero(remainingEp.dimension);
}
