import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

import '../helpers/builders.dart';

void main() {
  group('Costing strategies & UnitCostResolver', () {
    test(
      'LastPriceStrategy picks latest date and breaks ties by last line',
      () {
        const strategy = LastPriceStrategy();
        expect(strategy.unitCost(const []), isNull);

        final points = [
          PricePoint(
            ingredientId: 'ing-1',
            purchasedAt: DateTime.utc(2026, 12),
            quantity: Quantity.parse('1000', Unit.gram),
            totalPrice: Money.parse('2.00', 'EUR'),
          ),
          PricePoint(
            ingredientId: 'ing-1',
            purchasedAt: DateTime.utc(2026, 12, 10),
            quantity: Quantity.parse('1000', Unit.gram),
            totalPrice: Money.parse('3.00', 'EUR'),
          ),
          PricePoint(
            ingredientId: 'ing-1',
            purchasedAt: DateTime.utc(2026, 12, 10),
            quantity: Quantity.parse('1000', Unit.gram),
            totalPrice: Money.parse('4.00', 'EUR'),
          ),
        ];

        expect(strategy.unitCost(points), Money.parse('0.004', 'EUR'));
        expect(
          CostingStrategy.forMethod(CostingMethod.lastPrice),
          isA<LastPriceStrategy>(),
        );
      },
    );

    test('WeightedAverageStrategy divides total spent by total quantity', () {
      const strategy = WeightedAverageStrategy();
      expect(strategy.unitCost(const []), isNull);

      final points = [
        PricePoint(
          ingredientId: 'ing-1',
          purchasedAt: DateTime.utc(2026, 12),
          quantity: Quantity.parse('1000', Unit.gram),
          totalPrice: Money.parse('2.00', 'EUR'),
        ),
        PricePoint(
          ingredientId: 'ing-1',
          purchasedAt: DateTime.utc(2026, 12, 10),
          quantity: Quantity.parse('3000', Unit.gram),
          totalPrice: Money.parse('10.00', 'EUR'),
        ),
      ];

      // 12.00 / 4000 g = 0.003 EUR/g
      expect(strategy.unitCost(points), Money.parse('0.003', 'EUR'));
      expect(
        CostingStrategy.forMethod(CostingMethod.weightedAverage),
        isA<WeightedAverageStrategy>(),
      );
    });

    test('PurchaseHistory ignores deleted purchases', () {
      final active = aPurchase().withId('p1').build();
      final deleted = aPurchase().withId('p2').deleted().build();
      final history = PurchaseHistory([active, deleted]);

      expect(history.ingredientIds, ['ing-1']);
      expect(
        history.purchasedQuantityFor('ing-1'),
        Quantity.parse('1000', Unit.gram),
      );
      expect(history.purchasedQuantityFor('unknown'), isNull);
      expect(history.pricePointsFor('unknown'), isEmpty);

      const resolver = UnitCostResolver();
      final costs = resolver.resolve(history, const LastPriceStrategy());
      expect(costs['ing-1'], Money.parse('0.0024', 'EUR'));

      // Falls back to defaultUnitCost when an ingredient has no purchases,
      // while purchases still override defaultUnitCost when present.
      final withFallback = resolver.resolve(
        history,
        const LastPriceStrategy(),
        ingredientsById: {
          'ing-1': anIngredient()
              .withId('ing-1')
              .withDefaultUnitCost(Money.parse('0.009', 'EUR'))
              .build(),
          'ing-direct': anIngredient()
              .withId('ing-direct')
              .withName('Parmigiano')
              .withDefaultUnitCost(Money.parse('0.024', 'EUR'))
              .build(),
        },
      );
      expect(withFallback['ing-1'], Money.parse('0.0024', 'EUR'));
      expect(withFallback['ing-direct'], Money.parse('0.024', 'EUR'));
    });
  });

  group('RecipeCostCalculator', () {
    test('divides recipe cost by portions for multi-portion recipes', () {
      final pasta = anIngredient().withId('pasta').build();
      final recipe = aRecipe().withPortions('4').withLines([
        RecipeLine(
          id: 'l1',
          ingredientId: 'pasta',
          quantity: Quantity.parse('400', Unit.gram),
        ),
      ]).build();

      final cost = const RecipeCostCalculator().calculate(
        recipe: recipe,
        ingredientsById: {'pasta': pasta},
        apUnitCosts: {'pasta': Money.parse('0.0025', 'EUR')},
        qFactor: Percentage.zero,
        currency: 'EUR',
      );

      expect(cost.total, Money.parse('1.00', 'EUR'));
      expect(cost.perPortion, Money.parse('0.25', 'EUR'));
      expect(cost.lines.single.share, Percentage.hundred);
      expect(cost.isComplete, isTrue);
      expect(cost.unpricedIngredientIds, isEmpty);
    });

    test('reports unpriced ingredients without crashing', () {
      final pasta = anIngredient().withId('pasta').build();
      final recipe = aRecipe().withLines([
        RecipeLine(
          id: 'l1',
          ingredientId: 'pasta',
          quantity: Quantity.parse('100', Unit.gram),
        ),
      ]).build();

      final cost = const RecipeCostCalculator().calculate(
        recipe: recipe,
        ingredientsById: {'pasta': pasta},
        apUnitCosts: const {},
        qFactor: Percentage.parsePercent('3'),
        currency: 'EUR',
      );

      expect(cost.isComplete, isFalse);
      expect(cost.unpricedIngredientIds, {'pasta'});
      expect(cost.lines.single.share, isNull);
      expect(cost.perPortion, Money.zero('EUR'));
    });
  });

  group('PriceSuggester & PriceAnalyzer', () {
    const suggester = PriceSuggester();
    const analyzer = PriceAnalyzer();

    test('suggests prices from target food cost and added % on cost', () {
      final cost = Money.parse('3.00', 'EUR');
      final vat = Percentage.parsePercent('10');

      final byFc = suggester
          .fromTargetFoodCost(
            costPerPortion: cost,
            targetFoodCost: Percentage.parsePercent('30'),
            vatRate: vat,
          )
          .valueOrNull!;
      expect(byFc.net, Money.parse('10.00', 'EUR'));
      expect(byFc.gross, Money.parse('11.00', 'EUR'));

      final byMarkup = suggester
          .fromMarkup(
            costPerPortion: cost,
            markup: Percentage.parsePercent('200'),
            vatRate: vat,
          )
          .valueOrNull!;
      expect(byMarkup.net, Money.parse('9.00', 'EUR'));
      expect(byMarkup.gross, Money.parse('9.90', 'EUR'));
    });

    test('rejects invalid percentages and non-positive menu prices', () {
      final cost = Money.parse('3.00', 'EUR');
      final vat = Percentage.parsePercent('10');

      expect(
        suggester
            .fromTargetFoodCost(
              costPerPortion: cost,
              targetFoodCost: Percentage.zero,
              vatRate: vat,
            )
            .isOk,
        isFalse,
      );
      expect(
        suggester
            .fromTargetFoodCost(
              costPerPortion: cost,
              targetFoodCost: Percentage.hundred,
              vatRate: vat,
            )
            .isOk,
        isFalse,
      );
      expect(
        suggester
            .fromMarkup(
              costPerPortion: cost,
              markup: Percentage.parsePercent('-5'),
              vatRate: vat,
            )
            .isOk,
        isFalse,
      );
      expect(
        suggester
            .fromMarkup(
              costPerPortion: cost,
              markup: Percentage.parsePercent('50'),
              vatRate: Percentage.parsePercent('-1'),
            )
            .isOk,
        isFalse,
      );
      expect(
        analyzer
            .analyze(
              costPerPortion: cost,
              menuPrice: Money.zero('EUR'),
              vatRate: vat,
            )
            .isOk,
        isFalse,
      );
      expect(
        analyzer
            .analyze(
              costPerPortion: cost,
              menuPrice: Money.parse('10', 'EUR'),
              vatRate: Percentage.parsePercent('-1'),
            )
            .isOk,
        isFalse,
      );
    });

    test('returns null markup when plate cost is zero', () {
      final analysis = analyzer
          .analyze(
            costPerPortion: Money.zero('EUR'),
            menuPrice: Money.parse('11.00', 'EUR'),
            vatRate: Percentage.parsePercent('10'),
          )
          .valueOrNull!;

      expect(analysis.net, Money.parse('10.00', 'EUR'));
      expect(analysis.vatAmount, Money.parse('1.00', 'EUR'));
      expect(analysis.markup, isNull);
      expect(analysis.foodCost, Percentage.zero);
      expect(analysis.grossProfit, Money.parse('10.00', 'EUR'));
    });
  });

  group('Production planning & leftovers', () {
    test(
      'handles empty recipes, zero stock, duplicate lines and shortages',
      () {
        final pasta = anIngredient().withId('pasta').build();
        final butter = anIngredient().withId('butter').build();

        final emptyPlan = const PortionPlanner().plan(
          recipe: aRecipe().withLines(const []).build(),
          availableEp: const {},
        );
        expect(emptyPlan.maxPortions, 0);
        expect(emptyPlan.limitingIngredientIds, isEmpty);

        // Butter appears in two lines (20 g + 30 g = 50 g / 2 = 25 g/portion).
        final recipe = aRecipe().withPortions('2').withLines([
          RecipeLine(
            id: 'l1',
            ingredientId: 'pasta',
            quantity: Quantity.parse('200', Unit.gram),
          ),
          RecipeLine(
            id: 'l2',
            ingredientId: 'butter',
            quantity: Quantity.parse('20', Unit.gram),
          ),
          RecipeLine(
            id: 'l3',
            ingredientId: 'butter',
            quantity: Quantity.parse('30', Unit.gram),
          ),
        ]).build();

        final plan = const PortionPlanner().plan(
          recipe: recipe,
          availableEp: {
            pasta.id: Quantity.parse('500', Unit.gram), // 5 portions
            butter.id: Quantity.parse('125', Unit.gram), // 5 portions (tie!)
          },
        );
        expect(plan.maxPortions, 5);
        expect(plan.limitingIngredientIds, {'pasta', 'butter'});

        // Asking for 8 portions produces shortages on both
        final leftovers = const LeftoverCalculator().calculate(
          recipe: recipe,
          availableEp: {
            pasta.id: Quantity.parse('500', Unit.gram),
            butter.id: Quantity.parse('125', Unit.gram),
          },
          portions: Decimal.fromInt(8),
        );
        expect(leftovers.first.isShortage, isTrue);
        expect(leftovers.first.shortageEp, Quantity.parse('300', Unit.gram));
        expect(leftovers.last.shortageEp, Quantity.parse('75', Unit.gram));

        // Asking for 2 portions leaves surplus
        final surplus = const LeftoverCalculator().calculate(
          recipe: recipe,
          availableEp: {pasta.id: Quantity.parse('500', Unit.gram)},
          portions: Decimal.fromInt(2),
        );
        expect(surplus.first.isShortage, isFalse);
        expect(surplus.first.shortageEp, Quantity.zero(Dimension.mass));
        expect(surplus.first.remainingEp, Quantity.parse('300', Unit.gram));

        expect(
          () => const LeftoverCalculator().calculate(
            recipe: recipe,
            availableEp: const {},
            portions: Decimal.fromInt(-1),
          ),
          throwsArgumentError,
        );
      },
    );

    test('StockCalculator subtracts consumed stock and clamps at zero', () {
      final guanciale = anIngredient()
          .withId('guanciale')
          .withYieldPercent('90')
          .build();
      final purchase = aPurchase().withLines([
        PurchaseLine(
          id: 'p1',
          ingredientId: 'guanciale',
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('18.00', 'EUR'),
        ),
      ]).build();

      final stock = const StockCalculator().availableEp(
        history: PurchaseHistory([purchase]),
        ingredientsById: {'guanciale': guanciale},
        consumedEp: {'guanciale': Quantity.parse('1000', Unit.gram)},
      );
      expect(stock['guanciale'], Quantity.zero(Dimension.mass));
    });

    test(
      'costs, stocks and plans recipes across mixed dimensions (US-104)',
      () {
        // Olive oil: tracked in ml (volume), density 0.91 g/ml.
        // Bought 1 l for €9.10 (€0.0091/ml) and 910 g (1000 ml) for €10.90.
        final oil = anIngredient()
            .withId('oil')
            .withName('Olive oil')
            .withDimension(Dimension.volume)
            .withDensityGPerMl('0.91')
            .build();
        // Eggs: tracked in pc (count), 60 g/pc.
        // Bought 30 pc for €7.50 (€0.25/pc).
        final eggs = anIngredient()
            .withId('eggs')
            .withName('Eggs')
            .withDimension(Dimension.count)
            .withGramsPerPiece('60')
            .build();
        final byId = {'oil': oil, 'eggs': eggs};

        final p1 = aPurchase().withId('p1').withLines([
          PurchaseLine(
            id: 'pl1',
            ingredientId: 'oil',
            packCount: Decimal.one,
            packSize: Quantity.parse('1', Unit.litre),
            totalPrice: Money.parse('9.10', 'EUR'),
          ),
          PurchaseLine(
            id: 'pl2',
            ingredientId: 'eggs',
            packCount: Decimal.one,
            packSize: Quantity.parse('30', Unit.piece),
            totalPrice: Money.parse('7.50', 'EUR'),
          ),
        ]).build();
        final p2 = aPurchase().withId('p2').withLines([
          PurchaseLine(
            id: 'pl3',
            ingredientId: 'oil',
            packCount: Decimal.one,
            packSize: Quantity.parse('910', Unit.gram), // = 1000 ml
            totalPrice: Money.parse('10.90', 'EUR'),
          ),
        ]).build();

        final history = PurchaseHistory([p1, p2], ingredientsById: byId);
        // Weighted average oil: €20.00 / 2000 ml = €0.01/ml.
        final costs = const UnitCostResolver().resolve(
          history,
          const WeightedAverageStrategy(),
        );
        expect(costs['oil'], Money.parse('0.01', 'EUR'));
        expect(costs['eggs'], Money.parse('0.25', 'EUR'));

        // Recipe uses 91 g oil (= 100 ml -> €1.00) and
        // 120 g eggs (= 2 pc -> €0.50).
        final recipe = aRecipe().withPortions('1').withLines([
          RecipeLine(
            id: 'rl1',
            ingredientId: 'oil',
            quantity: Quantity.parse('91', Unit.gram),
          ),
          RecipeLine(
            id: 'rl2',
            ingredientId: 'eggs',
            quantity: Quantity.parse('120', Unit.gram),
          ),
        ]).build();

        final cost = const RecipeCostCalculator().calculate(
          recipe: recipe,
          ingredientsById: byId,
          apUnitCosts: costs,
          qFactor: Percentage.zero,
          currency: 'EUR',
        );
        expect(cost.total, Money.parse('1.50', 'EUR'));
        expect(cost.perPortion, Money.parse('1.50', 'EUR'));

        final stock = const StockCalculator().availableEp(
          history: history,
          ingredientsById: byId,
        );
        expect(stock['oil'], Quantity.parse('2000', Unit.millilitre));
        expect(stock['eggs'], Quantity.parse('30', Unit.piece));

        // 2000 ml / 100 ml = 20 portions; 30 pc / 2 pc = 15 portions (limiting).
        final plan = const PortionPlanner().plan(
          recipe: recipe,
          availableEp: stock,
          ingredientsById: byId,
        );
        expect(plan.maxPortions, 15);
        expect(plan.limitingIngredientIds, {'eggs'});

        final leftovers = const LeftoverCalculator().calculate(
          recipe: recipe,
          availableEp: stock,
          portions: Decimal.fromInt(15),
          ingredientsById: byId,
        );
        expect(
          leftovers.first.remainingEp,
          Quantity.parse('500', Unit.millilitre),
        );
        expect(leftovers.last.remainingEp, Quantity.zero(Dimension.count));

        // Gracefully handles later removal of density without crashing.
        final oilNoDensity = anIngredient()
            .withId('oil')
            .withName('Olive oil')
            .withDimension(Dimension.volume)
            .build();
        final historyAfterClear = PurchaseHistory(
          [p1, p2],
          ingredientsById: {'oil': oilNoDensity, 'eggs': eggs},
        );
        expect(
          historyAfterClear.purchasedQuantityFor('oil'),
          Quantity.parse('1000', Unit.millilitre),
        );
        final costAfterClear = const RecipeCostCalculator().calculate(
          recipe: recipe,
          ingredientsById: {'oil': oilNoDensity, 'eggs': eggs},
          apUnitCosts: costs,
          qFactor: Percentage.zero,
          currency: 'EUR',
        );
        expect(costAfterClear.unpricedIngredientIds, {'oil'});
        final planAfterClear = const PortionPlanner().plan(
          recipe: recipe,
          availableEp: stock,
          ingredientsById: {'oil': oilNoDensity, 'eggs': eggs},
        );
        expect(planAfterClear.maxPortions, 0);
        final leftoverAfterClear = const LeftoverCalculator().calculate(
          recipe: recipe,
          availableEp: stock,
          portions: Decimal.one,
          ingredientsById: {'oil': oilNoDensity, 'eggs': eggs},
        );
        expect(leftoverAfterClear.first.isShortage, isTrue);
      },
    );
  });
}
