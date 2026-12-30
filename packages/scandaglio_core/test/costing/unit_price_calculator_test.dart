import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:test/test.dart';

void main() {
  group('UnitPriceCalculator', () {
    const calc = UnitPriceCalculator();

    test('computes exact base unit cost for pack quantities', () {
      // Panna: €3.00 for 250 ml -> €0.012/ml (€12.00/l).
      final panna = calc.toBaseUnitCostFromAmount(
        price: Money.parse('3.00', 'EUR'),
        amount: Decimal.fromInt(250),
        unit: Unit.millilitre,
      );
      expect(panna, Money.parse('0.012', 'EUR'));
      expect(panna! * Decimal.fromInt(250), Money.parse('3.00', 'EUR'));
      expect(panna * Decimal.fromInt(100), Money.parse('1.20', 'EUR'));

      // Butter: €2.80 for 250 g -> €0.0112/g (€11.20/kg).
      final butter = calc.toBaseUnitCost(
        price: Money.parse('2.80', 'EUR'),
        packQuantity: Quantity.parse('250', Unit.gram),
      );
      expect(butter, Money.parse('0.0112', 'EUR'));

      // Eggs: €3.60 for 6 pc -> €0.60/pc.
      final eggs = calc.toBaseUnitCostFromAmount(
        price: Money.parse('3.60', 'EUR'),
        amount: Decimal.fromInt(6),
        unit: Unit.piece,
      );
      expect(eggs, Money.parse('0.60', 'EUR'));

      // Default amount (omitted) equals 1 unit (€18.00 / 1 kg -> €0.018/g).
      final defaultKg = calc.toBaseUnitCostFromAmount(
        price: Money.parse('18.00', 'EUR'),
        unit: Unit.kilogram,
      );
      expect(defaultKg, Money.parse('0.018', 'EUR'));
    });

    test('converts cross-dimension pack price via ingredient density', () {
      final oil = Ingredient(
        id: 'ing-oil',
        workspaceId: 'ws-1',
        name: 'Olive oil',
        dimension: Dimension.volume,
        yieldRate: Percentage.hundred,
        densityGPerMl: Decimal.parse('0.91'),
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );

      // €9.10 for 910 g of oil (= 1000 ml) -> €0.0091/ml (€9.10/l).
      final costPerMl = calc.toBaseUnitCostFromAmount(
        price: Money.parse('9.10', 'EUR'),
        amount: Decimal.fromInt(910),
        unit: Unit.gram,
        ingredient: oil,
      );
      expect(costPerMl, Money.parse('0.0091', 'EUR'));
    });

    test('returns null on negative price, non-positive pack, or mismatch', () {
      final oil = Ingredient(
        id: 'ing-oil',
        workspaceId: 'ws-1',
        name: 'Olive oil',
        dimension: Dimension.volume,
        yieldRate: Percentage.hundred,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );

      expect(
        calc.toBaseUnitCostFromAmount(
          price: Money.parse('-1', 'EUR'),
          amount: Decimal.fromInt(250),
          unit: Unit.millilitre,
        ),
        isNull,
      );
      expect(
        calc.toBaseUnitCostFromAmount(
          price: Money.parse('3', 'EUR'),
          amount: Decimal.zero,
          unit: Unit.millilitre,
        ),
        isNull,
      );
      expect(
        calc.toBaseUnitCostFromAmount(
          price: Money.parse('3', 'EUR'),
          amount: Decimal.fromInt(250),
          unit: Unit.gram,
          ingredient: oil,
        ),
        isNull,
      );
    });

    test(
      'SaveRecipeWithIngredients auto-creates ingredient from pack price '
      'and rejects non-positive priceAmount',
      () async {
        final clock = FakeClock(DateTime.utc(2026, 12, 30));
        final ids = SequentialIdGenerator();
        final ingRepo = InMemoryIngredientRepository();
        final recRepo = InMemoryRecipeRepository();
        addTearDown(() async {
          await ingRepo.dispose();
          await recRepo.dispose();
        });

        final saveWithIngs = SaveRecipeWithIngredients(
          saveIngredient: SaveIngredient(
            repository: ingRepo,
            clock: clock,
            ids: ids,
          ),
          saveRecipe: SaveRecipe(repository: recRepo, clock: clock, ids: ids),
        );

        final bad = await saveWithIngs(
          workspaceId: 'ws-1',
          currency: 'EUR',
          name: 'Panna cotta',
          portions: Decimal.one,
          existingIngredientsById: const {},
          lines: [
            QuickRecipeLineInput(
              ingredientName: 'Panna',
              quantity: Quantity.parse('250', Unit.millilitre),
              unitPrice: Money.parse('3.00', 'EUR'),
              priceAmount: Decimal.zero,
              priceUnit: Unit.millilitre,
            ),
          ],
        );
        expect(
          (bad.failureOrNull! as ValidationFailure).codes,
          contains(ValidationCode.quantityNotPositive),
        );

        final ok = await saveWithIngs(
          workspaceId: 'ws-1',
          currency: 'EUR',
          name: 'Panna cotta',
          portions: Decimal.one,
          existingIngredientsById: const {},
          lines: [
            QuickRecipeLineInput(
              ingredientName: 'Panna',
              quantity: Quantity.parse('250', Unit.millilitre),
              unitPrice: Money.parse('3.00', 'EUR'),
              priceAmount: Decimal.fromInt(250),
              priceUnit: Unit.millilitre,
            ),
          ],
        );
        expect(ok.isOk, isTrue);
        final savedIngredients = await ingRepo.watchAll('ws-1').first;
        final panna = savedIngredients.single;
        expect(panna.name, 'Panna');
        expect(panna.defaultUnitCost, Money.parse('0.012', 'EUR'));
      },
    );
  });
}
