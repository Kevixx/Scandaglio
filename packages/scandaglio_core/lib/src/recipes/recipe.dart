import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/recipes/recipe_line.dart';
import 'package:scandaglio_core/src/shared/list_equality.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// A dish or preparation made of ingredient lines, for [portions] portions.
@immutable
final class Recipe {
  /// Creates a recipe.
  Recipe({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.portions,
    required List<RecipeLine> lines,
    required this.createdAt,
    required this.updatedAt,
    this.qFactor,
    this.targetFoodCost,
    this.menuPrice,
    this.notes = '',
    this.deletedAt,
  }) : lines = List.unmodifiable(lines);

  /// UUID v7.
  final String id;

  /// Workspace (restaurant) this recipe belongs to.
  final String workspaceId;

  /// Display name, e.g. "Spaghetti alla carbonara".
  final String name;

  /// How many portions the lines yield (≥ 1, decimals allowed).
  final Decimal portions;

  /// Ingredient lines for the whole recipe (unmodifiable).
  final List<RecipeLine> lines;

  /// Recipe-specific Q-factor; `null` uses the workspace default.
  final Percentage? qFactor;

  /// Recipe-specific target food cost %; `null` uses the workspace default
  /// (US-409).
  final Percentage? targetFoodCost;

  /// Menu price of one portion **including VAT**; `null` when not priced.
  final Money? menuPrice;

  /// Free-text notes.
  final String notes;

  /// Creation instant (UTC).
  final DateTime createdAt;

  /// Last update instant (UTC).
  final DateTime updatedAt;

  /// Soft-delete instant (UTC); `null` while active.
  final DateTime? deletedAt;

  /// Whether this recipe has been deleted (soft-deleted).
  bool get isDeleted => deletedAt != null;

  /// Effective target food cost % for this recipe, falling back to
  /// [workspaceDefault] when no per-recipe target is set.
  Percentage effectiveTargetFoodCost(Percentage workspaceDefault) =>
      targetFoodCost ?? workspaceDefault;

  /// A copy deleted at [at].
  Recipe markDeleted(DateTime at) => Recipe(
    id: id,
    workspaceId: workspaceId,
    name: name,
    portions: portions,
    lines: lines,
    qFactor: qFactor,
    targetFoodCost: targetFoodCost,
    menuPrice: menuPrice,
    notes: notes,
    createdAt: createdAt,
    updatedAt: at,
    deletedAt: at,
  );

  @override
  bool operator ==(Object other) =>
      other is Recipe &&
      other.id == id &&
      other.workspaceId == workspaceId &&
      other.name == name &&
      other.portions == portions &&
      kListEquality.equals(other.lines, lines) &&
      other.qFactor == qFactor &&
      other.targetFoodCost == targetFoodCost &&
      other.menuPrice == menuPrice &&
      other.notes == notes &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    name,
    portions,
    kListEquality.hash(lines),
    qFactor,
    targetFoodCost,
    menuPrice,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
}
