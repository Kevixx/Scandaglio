import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';
import 'package:scandaglio_core/src/shared/unit.dart';

/// Pure exact-Decimal converter between pack prices (e.g. `€3.00` for `250 ml`
/// of cream or `€2.80` for `250 g` of butter) and canonical AP base-unit costs
/// (`g`, `ml`, or `pc`).
final class UnitPriceCalculator {
  /// Creates a unit-price calculator.
  const UnitPriceCalculator();

  /// Converts [price] paid for [packQuantity] into AP cost per canonical base
  /// unit (`g`, `ml`, or `pc`) of [ingredient] (or of [packQuantity]'s
  /// dimension when [ingredient] is `null`).
  ///
  /// Returns `null` when [price] is negative, [packQuantity] is not positive,
  /// or [packQuantity]'s unit is incompatible with [ingredient].
  Money? toBaseUnitCost({
    required Money price,
    required Quantity packQuantity,
    Ingredient? ingredient,
  }) {
    if (price.isNegative || !packQuantity.isPositive) return null;
    if (ingredient != null) {
      if (!ingredient.acceptsUnit(packQuantity.unit)) return null;
      final inBase = ingredient.toBaseQuantity(packQuantity);
      if (inBase.amount <= Decimal.zero) return null;
      return price.dividedBy(inBase.amount);
    }
    return price.dividedBy(packQuantity.baseAmount);
  }

  /// Convenience helper accepting separate [amount] (defaults to `1`) and
  /// [unit].
  Money? toBaseUnitCostFromAmount({
    required Money price,
    required Unit unit,
    Decimal? amount,
    Ingredient? ingredient,
  }) => toBaseUnitCost(
    price: price,
    packQuantity: Quantity(amount ?? Decimal.one, unit),
    ingredient: ingredient,
  );
}
