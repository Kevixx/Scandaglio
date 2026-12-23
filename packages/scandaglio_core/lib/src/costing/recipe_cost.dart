import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/costing/line_cost.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// Full cost breakdown of a recipe (US-401, US-402).
@immutable
final class RecipeCost {
  /// Creates a recipe cost.
  RecipeCost({
    required List<LineCost> lines,
    required this.subtotal,
    required this.qFactor,
    required this.qFactorAmount,
    required this.total,
    required this.portions,
    required this.perPortion,
  }) : lines = List.unmodifiable(lines);

  /// Per-line breakdown, in recipe order.
  final List<LineCost> lines;

  /// Σ priced line costs.
  final Money subtotal;

  /// Q-factor applied.
  final Percentage qFactor;

  /// subtotal × Q-factor.
  final Money qFactorAmount;

  /// subtotal + Q-factor amount (whole recipe).
  final Money total;

  /// Portions the recipe yields.
  final Decimal portions;

  /// total ÷ portions — the plate cost.
  final Money perPortion;

  /// Ingredients without any purchase price (their lines cost nothing).
  Set<String> get unpricedIngredientIds => {
    for (final line in lines)
      if (!line.isPriced) line.ingredientId,
  };

  /// Whether every line has a price, so the cost is reliable.
  bool get isComplete => lines.every((line) => line.isPriced);
}
