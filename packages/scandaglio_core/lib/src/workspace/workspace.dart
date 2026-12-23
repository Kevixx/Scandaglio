import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/workspace/costing_method.dart';

/// A workspace (one restaurant) and its costing defaults (US-703).
@immutable
final class Workspace {
  /// Creates a workspace.
  const Workspace({
    required this.id,
    required this.name,
    required this.currency,
    required this.vatRate,
    required this.targetFoodCost,
    required this.defaultQFactor,
    required this.costingMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  /// UUID v7. Every other entity references it as `workspaceId`.
  final String id;

  /// Restaurant name.
  final String name;

  /// ISO 4217 currency, e.g. `EUR`.
  final String currency;

  /// VAT applied to menu prices (Italy restaurants: 10 %).
  final Percentage vatRate;

  /// Target food cost % used to suggest prices.
  final Percentage targetFoodCost;

  /// Q-factor applied to recipes without their own.
  final Percentage defaultQFactor;

  /// How ingredient unit costs are chosen.
  final CostingMethod costingMethod;

  /// Creation instant (UTC).
  final DateTime createdAt;

  /// Last update instant (UTC).
  final DateTime updatedAt;

  /// A copy with the given settings replaced.
  Workspace copyWith({
    String? name,
    String? currency,
    Percentage? vatRate,
    Percentage? targetFoodCost,
    Percentage? defaultQFactor,
    CostingMethod? costingMethod,
    DateTime? updatedAt,
  }) => Workspace(
    id: id,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    vatRate: vatRate ?? this.vatRate,
    targetFoodCost: targetFoodCost ?? this.targetFoodCost,
    defaultQFactor: defaultQFactor ?? this.defaultQFactor,
    costingMethod: costingMethod ?? this.costingMethod,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Workspace &&
      other.id == id &&
      other.name == name &&
      other.currency == currency &&
      other.vatRate == vatRate &&
      other.targetFoodCost == targetFoodCost &&
      other.defaultQFactor == defaultQFactor &&
      other.costingMethod == costingMethod &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    currency,
    vatRate,
    targetFoodCost,
    defaultQFactor,
    costingMethod,
    createdAt,
    updatedAt,
  );
}
