import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// A purchasable product used in purchases and recipes.
@immutable
final class Ingredient {
  /// Creates an ingredient.
  const Ingredient({
    required this.id,
    required this.workspaceId,
    required this.name,
    required this.dimension,
    required this.yieldRate,
    required this.createdAt,
    required this.updatedAt,
    this.category = '',
    this.deletedAt,
  });

  /// UUID v7.
  final String id;

  /// Workspace (restaurant) this ingredient belongs to.
  final String workspaceId;

  /// Display name, e.g. "Guanciale".
  final String name;

  /// Free-text category, e.g. "Meat". Empty when not set.
  final String category;

  /// Whether it is measured by mass, volume or count.
  final Dimension dimension;

  /// Edible portion ÷ as purchased (0 % exclusive to 100 %).
  final Percentage yieldRate;

  /// Creation instant (UTC).
  final DateTime createdAt;

  /// Last update instant (UTC).
  final DateTime updatedAt;

  /// Soft-delete instant (UTC); `null` while active.
  final DateTime? deletedAt;

  /// Whether this ingredient has been deleted.
  bool get isDeleted => deletedAt != null;

  /// Cost of one usable (edible-portion) base unit, given the price paid per
  /// base unit: `paid ÷ yield`. Trimming waste makes usable product dearer.
  Money edibleUnitCost(Money paidUnitCost) =>
      paidUnitCost.dividedBy(yieldRate.fraction);

  /// A copy marked as deleted at [at].
  Ingredient markDeleted(DateTime at) => Ingredient(
    id: id,
    workspaceId: workspaceId,
    name: name,
    category: category,
    dimension: dimension,
    yieldRate: yieldRate,
    createdAt: createdAt,
    updatedAt: at,
    deletedAt: at,
  );

  @override
  bool operator ==(Object other) =>
      other is Ingredient &&
      other.id == id &&
      other.workspaceId == workspaceId &&
      other.name == name &&
      other.category == category &&
      other.dimension == dimension &&
      other.yieldRate == yieldRate &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    name,
    category,
    dimension,
    yieldRate,
    createdAt,
    updatedAt,
    deletedAt,
  );

  @override
  String toString() => 'Ingredient($name, $dimension, yield $yieldRate)';
}
