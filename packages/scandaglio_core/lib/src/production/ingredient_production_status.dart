import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Stock availability of one ingredient for a given recipe.
@immutable
final class IngredientProductionStatus {
  /// Creates an availability record.
  const IngredientProductionStatus({
    required this.ingredientId,
    required this.availableEp,
    required this.neededPerPortionEp,
    required this.possiblePortions,
    required this.isLimiting,
    required this.leftoverAtMaxEp,
  });

  /// The ingredient evaluated.
  final String ingredientId;

  /// Usable edible-portion quantity on hand, in base units.
  final Quantity availableEp;

  /// Edible-portion quantity needed for one portion, in base units.
  final Quantity neededPerPortionEp;

  /// Exact number of portions this ingredient alone allows
  /// (`availableEp ÷ neededPerPortionEp`).
  final Decimal possiblePortions;

  /// Whether this ingredient hits the lowest [possiblePortions] and
  /// caps total production.
  final bool isLimiting;

  /// Leftover edible-portion quantity after producing the plan's max
  /// portions, in base units.
  final Quantity leftoverAtMaxEp;
}
