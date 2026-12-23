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
  });
}
