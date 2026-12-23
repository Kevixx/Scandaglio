import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/decimal_division.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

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
    this.defaultUnitCost,
    this.densityGPerMl,
    this.gramsPerPiece,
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

  /// Optional direct AP price per base unit (`g`, `ml`, or `pc`), used when
  /// the ingredient has no recorded purchases yet.
  final Money? defaultUnitCost;

  /// Optional density in grams per millilitre (g/ml), e.g. `0.91` for olive
  /// oil. Enables mass ↔ volume conversions (US-104).
  final Decimal? densityGPerMl;

  /// Optional average weight per piece in grams (g/pc), e.g. `60` for an egg.
  /// Enables count ↔ mass conversions (US-104).
  final Decimal? gramsPerPiece;

  /// Creation instant (UTC).
  final DateTime createdAt;

  /// Last update instant (UTC).
  final DateTime updatedAt;

  /// Soft-delete instant (UTC); `null` while active.
  final DateTime? deletedAt;

  /// Whether this ingredient has been deleted.
  bool get isDeleted => deletedAt != null;

  /// Whether a quantity in [unit] can be converted to this ingredient's base
  /// [dimension] using its configured conversion factors (US-104).
  bool acceptsUnit(Unit unit) => _canConvert(unit.dimension, dimension);

  /// Every [Unit] that purchases and recipes may use for this ingredient.
  List<Unit> get allowedUnits =>
      Unit.values.where(acceptsUnit).toList(growable: false);

  /// Converts [quantity] into this ingredient's canonical base unit (`g`,
  /// `ml`, or `pc`) using exact [Decimal] arithmetic (US-104).
  ///
  /// Throws [ArgumentError] if the required conversion factor
  /// ([densityGPerMl] and/or [gramsPerPiece]) is missing; validate with
  /// [acceptsUnit] first.
  Quantity toBaseQuantity(Quantity quantity) {
    final from = quantity.dimension;
    if (from == dimension) return quantity.toBase();
    if (!_canConvert(from, dimension)) {
      throw ArgumentError(
        'Cannot convert ${quantity.unit.code} ($from) to $dimension '
        'for ingredient $name without conversion factors',
      );
    }
    final grams = _toGrams(quantity.baseAmount, from);
    final targetAmount = _fromGrams(grams, dimension);
    return Quantity(targetAmount, dimension.baseUnit);
  }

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
    defaultUnitCost: defaultUnitCost,
    densityGPerMl: densityGPerMl,
    gramsPerPiece: gramsPerPiece,
    createdAt: createdAt,
    updatedAt: at,
    deletedAt: at,
  );

  bool _canConvert(Dimension from, Dimension to) {
    if (from == to) return true;
    final needsDensity = from == Dimension.volume || to == Dimension.volume;
    final needsPieceWeight = from == Dimension.count || to == Dimension.count;
    if (needsDensity && densityGPerMl == null) return false;
    if (needsPieceWeight && gramsPerPiece == null) return false;
    return true;
  }

  Decimal _toGrams(Decimal baseAmount, Dimension from) => switch (from) {
    Dimension.mass => baseAmount,
    Dimension.volume => baseAmount * densityGPerMl!, // Checked in _canConvert.
    Dimension.count => baseAmount * gramsPerPiece!, // Checked in _canConvert.
  };

  Decimal _fromGrams(Decimal grams, Dimension to) => switch (to) {
    Dimension.mass => grams,
    Dimension.volume => grams.dividedBy(
      densityGPerMl!, // Checked in _canConvert.
    ),
    Dimension.count => grams.dividedBy(
      gramsPerPiece!, // Checked in _canConvert.
    ),
  };

  @override
  bool operator ==(Object other) =>
      other is Ingredient &&
      other.id == id &&
      other.workspaceId == workspaceId &&
      other.name == name &&
      other.category == category &&
      other.dimension == dimension &&
      other.yieldRate == yieldRate &&
      other.defaultUnitCost == defaultUnitCost &&
      other.densityGPerMl == densityGPerMl &&
      other.gramsPerPiece == gramsPerPiece &&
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
    defaultUnitCost,
    densityGPerMl,
    gramsPerPiece,
    createdAt,
    updatedAt,
    deletedAt,
  );

  @override
  String toString() => 'Ingredient($name, $dimension, yield $yieldRate)';
}
