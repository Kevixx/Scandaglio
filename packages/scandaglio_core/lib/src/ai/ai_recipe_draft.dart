import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/ai/ai_recipe_line_draft.dart';
import 'package:scandaglio_core/src/shared/list_equality.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// Structured recipe draft proposed by the AI assistant before the chef
/// reviews, modifies, and saves it inside the recipe editor (US-308).
@immutable
final class AiRecipeDraft {
  /// Creates an [AiRecipeDraft].
  AiRecipeDraft({
    required this.name,
    required this.portions,
    required List<AiRecipeLineDraft> lines,
    this.notes = '',
    this.suggestedMenuPrice,
    this.qFactor,
    this.targetFoodCost,
  }) : lines = List.unmodifiable(lines);

  /// Proposed dish title.
  final String name;

  /// Number of portions yielded (`>= 1`).
  final Decimal portions;

  /// Ordered ingredient lines with quantities and optional estimated prices.
  final List<AiRecipeLineDraft> lines;

  /// Optional chef notes or prep summary.
  final String notes;

  /// Optional suggested gross menu price (incl. VAT).
  final Money? suggestedMenuPrice;

  /// Optional per-recipe Q-factor override.
  final Percentage? qFactor;

  /// Optional per-recipe target food cost override.
  final Percentage? targetFoodCost;

  @override
  bool operator ==(Object other) =>
      other is AiRecipeDraft &&
      other.name == name &&
      other.portions == portions &&
      kListEquality.equals(other.lines, lines) &&
      other.notes == notes &&
      other.suggestedMenuPrice == suggestedMenuPrice &&
      other.qFactor == qFactor &&
      other.targetFoodCost == targetFoodCost;

  @override
  int get hashCode => Object.hash(
    name,
    portions,
    kListEquality.hash(lines),
    notes,
    suggestedMenuPrice,
    qFactor,
    targetFoodCost,
  );
}
