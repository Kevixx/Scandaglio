import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

import 'helpers/builders.dart';

/// Mandatory test oracle matching docs/DOMAIN.md "Worked example — Spaghetti
/// alla carbonara (1 portion)".
void main() {
  test('matches the Spaghetti alla carbonara worked example in DOMAIN.md', () {
    final spaghetti = anIngredient()
        .withId('spaghetti')
        .withName('Spaghetti')
        .withDimension(Dimension.mass)
        .withYieldPercent('100')
        .build();
    final guanciale = anIngredient()
        .withId('guanciale')
        .withName('Guanciale')
        .withDimension(Dimension.mass)
        .withYieldPercent('90')
        .build();
    final pecorino = anIngredient()
        .withId('pecorino')
        .withName('Pecorino Romano')
        .withDimension(Dimension.mass)
        .withYieldPercent('100')
        .build();
    final eggs = anIngredient()
        .withId('eggs')
        .withName('Eggs')
        .withDimension(Dimension.count)
        .withYieldPercent('100')
        .build();

    final ingredients = {
      spaghetti.id: spaghetti,
      guanciale.id: guanciale,
      pecorino.id: pecorino,
      eggs.id: eggs,
    };

    final purchase = aPurchase().withLines([
      PurchaseLine(
        id: 'pl-1',
        ingredientId: spaghetti.id,
        packCount: Decimal.one,
        packSize: Quantity.parse('1', Unit.kilogram),
        totalPrice: Money.parse('2.40', 'EUR'),
      ),
      PurchaseLine(
        id: 'pl-2',
        ingredientId: guanciale.id,
        packCount: Decimal.one,
        packSize: Quantity.parse('1', Unit.kilogram),
        totalPrice: Money.parse('18.00', 'EUR'),
      ),
      PurchaseLine(
        id: 'pl-3',
        ingredientId: pecorino.id,
        packCount: Decimal.one,
        packSize: Quantity.parse('1', Unit.kilogram),
        totalPrice: Money.parse('22.00', 'EUR'),
      ),
      PurchaseLine(
        id: 'pl-4',
        ingredientId: eggs.id,
        packCount: Decimal.one,
        packSize: Quantity.parse('30', Unit.piece),
        totalPrice: Money.parse('7.50', 'EUR'),
      ),
    ]).build();

    final carbonara = aRecipe()
        .withName('Spaghetti alla carbonara')
        .withPortions('1')
        .withQFactor(Percentage.parsePercent('3'))
        .withMenuPrice(Money.parse('12.00', 'EUR'))
        .withLines([
          RecipeLine(
            id: 'rl-1',
            ingredientId: spaghetti.id,
            quantity: Quantity.parse('100', Unit.gram),
          ),
          RecipeLine(
            id: 'rl-2',
            ingredientId: guanciale.id,
            quantity: Quantity.parse('40', Unit.gram),
          ),
          RecipeLine(
            id: 'rl-3',
            ingredientId: pecorino.id,
            quantity: Quantity.parse('20', Unit.gram),
          ),
          RecipeLine(
            id: 'rl-4',
            ingredientId: eggs.id,
            quantity: Quantity.parse('2', Unit.piece),
          ),
        ])
        .build();

    // 1. Unit costs & recipe costing
    final history = PurchaseHistory([purchase]);
    final apUnitCosts = const UnitCostResolver().resolve(
      history,
      const LastPriceStrategy(),
    );

    final cost = const RecipeCostCalculator().calculate(
      recipe: carbonara,
      ingredientsById: ingredients,
      apUnitCosts: apUnitCosts,
      qFactor: carbonara.qFactor!, // Explicit Q-factor set above.
      currency: 'EUR',
    );

    expect(cost.lines[0].cost, Money.parse('0.2400', 'EUR'));
    expect(cost.lines[1].epUnitCost, Money.parse('0.0200', 'EUR'));
    expect(cost.lines[1].cost, Money.parse('0.8000', 'EUR'));
    expect(cost.lines[2].cost, Money.parse('0.4400', 'EUR'));
    expect(cost.lines[3].cost, Money.parse('0.5000', 'EUR'));
    expect(cost.subtotal, Money.parse('1.9800', 'EUR'));
    expect(cost.qFactorAmount, Money.parse('0.0594', 'EUR'));
    expect(cost.perPortion, Money.parse('2.0394', 'EUR'));
    expect(cost.perPortion.rounded(), Money.parse('2.04', 'EUR'));

    // 2. Pricing from target food cost 28 % with IVA 10 %
    final suggestion = const PriceSuggester()
        .fromTargetFoodCost(
          costPerPortion: cost.perPortion,
          targetFoodCost: Percentage.parsePercent('28'),
          vatRate: Percentage.parsePercent('10'),
        )
        .valueOrNull!;
    expect(suggestion.net.rounded(), Money.parse('7.28', 'EUR'));
    expect(suggestion.gross.rounded(), Money.parse('8.01', 'EUR'));

    // 3. Pricing analysis at €12.00 incl. IVA 10 %
    final analysis = const PriceAnalyzer()
        .analyze(
          costPerPortion: cost.perPortion,
          menuPrice: Money.parse('12.00', 'EUR'),
          vatRate: Percentage.parsePercent('10'),
        )
        .valueOrNull!;
    expect(analysis.net.rounded(), Money.parse('10.91', 'EUR'));
    expect(analysis.foodCost.percent.round(scale: 1), Decimal.parse('18.7'));
    expect(analysis.markup!.percent.round(scale: 1), Decimal.parse('434.9'));
    expect(analysis.grossProfit.rounded(), Money.parse('8.87', 'EUR'));

    // 4. Production planning & leftovers
    final availableEp = const StockCalculator().availableEp(
      history: history,
      ingredientsById: ingredients,
    );
    expect(availableEp[guanciale.id], Quantity.parse('900', Unit.gram));

    final plan = const PortionPlanner().plan(
      recipe: carbonara,
      availableEp: availableEp,
    );
    expect(plan.maxPortions, 10);
    expect(plan.limitingIngredientIds, {spaghetti.id});

    final byId = {for (final item in plan.ingredients) item.ingredientId: item};
    expect(byId[spaghetti.id]!.possiblePortions, Decimal.fromInt(10));
    expect(byId[spaghetti.id]!.leftoverAtMaxEp, Quantity.parse('0', Unit.gram));
    expect(byId[guanciale.id]!.possiblePortions, Decimal.parse('22.5'));
    expect(
      byId[guanciale.id]!.leftoverAtMaxEp,
      Quantity.parse('500', Unit.gram),
    );
    expect(byId[pecorino.id]!.possiblePortions, Decimal.fromInt(50));
    expect(
      byId[pecorino.id]!.leftoverAtMaxEp,
      Quantity.parse('800', Unit.gram),
    );
    expect(byId[eggs.id]!.possiblePortions, Decimal.fromInt(15));
    expect(byId[eggs.id]!.leftoverAtMaxEp, Quantity.parse('10', Unit.piece));
  });
}
