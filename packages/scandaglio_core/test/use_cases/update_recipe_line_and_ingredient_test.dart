import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:test/test.dart';

void main() {
  group('UpdateRecipeLineAndIngredient', () {
    late FakeClock clock;
    late SequentialIdGenerator ids;
    late InMemoryIngredientRepository ingredientRepo;
    late InMemoryPurchaseRepository purchaseRepo;
    late InMemoryRecipeRepository recipeRepo;
    late UpdateRecipeLineAndIngredient useCase;

    setUp(() {
      clock = FakeClock(DateTime.utc(2026, 12, 28, 12));
      ids = SequentialIdGenerator();
      ingredientRepo = InMemoryIngredientRepository();
      purchaseRepo = InMemoryPurchaseRepository();
      recipeRepo = InMemoryRecipeRepository();
      useCase = UpdateRecipeLineAndIngredient(
        saveIngredient: SaveIngredient(
          repository: ingredientRepo,
          clock: clock,
          ids: ids,
        ),
        savePurchase: SavePurchase(
          repository: purchaseRepo,
          clock: clock,
          ids: ids,
        ),
        saveRecipe: SaveRecipe(
          repository: recipeRepo,
          clock: clock,
          ids: ids,
        ),
      );
    });

    tearDown(() async {
      await ingredientRepo.dispose();
      await purchaseRepo.dispose();
      await recipeRepo.dispose();
    });

    test(
      'updates ingredient name, yield, direct price, and recipe line quantity '
      'when no purchases exist',
      () async {
        final pasta = Ingredient(
          id: 'ing-pasta',
          workspaceId: 'ws-1',
          name: 'Spaghetti',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          defaultUnitCost: Money.parse('0.0024', 'EUR'),
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await ingredientRepo.save(pasta);

        final recipe = Recipe(
          id: 'rec-1',
          workspaceId: 'ws-1',
          name: 'Carbonara',
          portions: Decimal.one,
          lines: [
            RecipeLine(
              id: 'line-1',
              ingredientId: pasta.id,
              quantity: Quantity.parse('100', Unit.gram),
            ),
          ],
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await recipeRepo.save(recipe);

        final result = await useCase(
          recipe: recipe,
          recipeLineId: 'line-1',
          ingredient: pasta,
          ingredientsById: {pasta.id: pasta},
          purchases: const [],
          currency: 'EUR',
          name: 'Spaghetti di Gragnano',
          quantity: Quantity.parse('120', Unit.gram),
          yieldRate: Percentage.parsePercent('95'),
          unitPrice: Money.parse('3.50', 'EUR'),
          priceUnit: Unit.kilogram,
          priceChanged: true,
        );

        expect(result.isOk, isTrue);
        final savedRecipe = result.valueOrNull!;
        expect(
          savedRecipe.lines.single.quantity,
          Quantity.parse('120', Unit.gram),
        );

        final savedIng = (await ingredientRepo.findById(pasta.id))!;
        expect(savedIng.name, 'Spaghetti di Gragnano');
        expect(savedIng.yieldRate, Percentage.parsePercent('95'));
        expect(savedIng.defaultUnitCost, Money.parse('0.0035', 'EUR'));

        // Supports pack-size pricing (e.g. €1.40 for 500 g -> €0.0028/g).
        final packResult = await useCase(
          recipe: savedRecipe,
          recipeLineId: 'line-1',
          ingredient: savedIng,
          ingredientsById: {savedIng.id: savedIng},
          purchases: const [],
          currency: 'EUR',
          name: savedIng.name,
          quantity: Quantity.parse('120', Unit.gram),
          yieldRate: savedIng.yieldRate,
          unitPrice: Money.parse('1.40', 'EUR'),
          priceAmount: Decimal.fromInt(500),
          priceUnit: Unit.gram,
          priceChanged: true,
        );
        expect(packResult.isOk, isTrue);
        expect(
          (await ingredientRepo.findById(pasta.id))!.defaultUnitCost,
          Money.parse('0.0028', 'EUR'),
        );

        // Rejects non-positive priceAmount.
        final badPack = await useCase(
          recipe: savedRecipe,
          recipeLineId: 'line-1',
          ingredient: savedIng,
          ingredientsById: {savedIng.id: savedIng},
          purchases: const [],
          currency: 'EUR',
          name: savedIng.name,
          quantity: Quantity.parse('120', Unit.gram),
          yieldRate: savedIng.yieldRate,
          unitPrice: Money.parse('1.40', 'EUR'),
          priceAmount: Decimal.zero,
          priceUnit: Unit.gram,
          priceChanged: true,
        );
        expect(
          (badPack.failureOrNull! as ValidationFailure).codes,
          contains(ValidationCode.quantityNotPositive),
        );
      },
    );

    test(
      'updates latest purchase line total price while preserving pack stock '
      'when price changes on a purchase-priced ingredient',
      () async {
        final guanciale = Ingredient(
          id: 'ing-guanciale',
          workspaceId: 'ws-1',
          name: 'Guanciale',
          dimension: Dimension.mass,
          yieldRate: Percentage.parsePercent('90'),
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await ingredientRepo.save(guanciale);

        final olderPurchase = Purchase(
          id: 'pur-old',
          workspaceId: 'ws-1',
          currency: 'EUR',
          purchasedAt: DateTime.utc(2026, 12),
          supplier: 'Old Market',
          lines: [
            PurchaseLine(
              id: 'pl-old',
              ingredientId: guanciale.id,
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('16.00', 'EUR'),
            ),
          ],
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        final latestPurchase = Purchase(
          id: 'pur-latest',
          workspaceId: 'ws-1',
          currency: 'EUR',
          purchasedAt: DateTime.utc(2026, 12, 20),
          supplier: 'Local Market',
          lines: [
            PurchaseLine(
              id: 'pl-latest',
              ingredientId: guanciale.id,
              packCount: Decimal.fromInt(2),
              packSize: Quantity.parse('500', Unit.gram),
              totalPrice: Money.parse('18.00', 'EUR'),
            ),
          ],
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await purchaseRepo.save(olderPurchase);
        await purchaseRepo.save(latestPurchase);

        final recipe = Recipe(
          id: 'rec-1',
          workspaceId: 'ws-1',
          name: 'Carbonara',
          portions: Decimal.one,
          lines: [
            RecipeLine(
              id: 'line-g',
              ingredientId: guanciale.id,
              quantity: Quantity.parse('40', Unit.gram),
            ),
          ],
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await recipeRepo.save(recipe);

        final result = await useCase(
          recipe: recipe,
          recipeLineId: 'line-g',
          ingredient: guanciale,
          ingredientsById: {guanciale.id: guanciale},
          purchases: [olderPurchase, latestPurchase],
          currency: 'EUR',
          name: 'Guanciale',
          quantity: Quantity.parse('50', Unit.gram),
          yieldRate: Percentage.parsePercent('90'),
          unitPrice: Money.parse('22.50', 'EUR'),
          priceUnit: Unit.kilogram,
          priceChanged: true,
        );

        expect(result.isOk, isTrue);
        final refreshedLatest = (await purchaseRepo.findById('pur-latest'))!;
        final refreshedLine = refreshedLatest.lines.single;
        expect(refreshedLine.packCount, Decimal.fromInt(2));
        expect(refreshedLine.packSize, Quantity.parse('500', Unit.gram));
        expect(refreshedLine.totalPrice, Money.parse('22.50', 'EUR'));

        // Older purchase stays untouched.
        final refreshedOld = (await purchaseRepo.findById('pur-old'))!;
        expect(
          refreshedOld.lines.single.totalPrice,
          Money.parse('16.00', 'EUR'),
        );

        // LastPriceStrategy immediately resolves the edited AP price.
        final history = PurchaseHistory([refreshedOld, refreshedLatest]);
        final apCosts = const UnitCostResolver().resolve(
          history,
          const LastPriceStrategy(),
          ingredientsById: {
            guanciale.id: (await ingredientRepo.findById(guanciale.id))!,
          },
        );
        expect(apCosts[guanciale.id], Money.parse('0.0225', 'EUR'));
      },
    );

    test('leaves purchases untouched when priceChanged is false', () async {
      final eggs = Ingredient(
        id: 'ing-eggs',
        workspaceId: 'ws-1',
        name: 'Eggs',
        dimension: Dimension.count,
        yieldRate: Percentage.hundred,
        createdAt: clock.nowUtc(),
        updatedAt: clock.nowUtc(),
      );
      await ingredientRepo.save(eggs);

      final purchase = Purchase(
        id: 'pur-1',
        workspaceId: 'ws-1',
        currency: 'EUR',
        purchasedAt: DateTime.utc(2026, 12, 20),
        lines: [
          PurchaseLine(
            id: 'pl-1',
            ingredientId: eggs.id,
            packCount: Decimal.one,
            packSize: Quantity.parse('30', Unit.piece),
            totalPrice: Money.parse('7.50', 'EUR'),
          ),
        ],
        createdAt: clock.nowUtc(),
        updatedAt: clock.nowUtc(),
      );
      await purchaseRepo.save(purchase);

      final recipe = Recipe(
        id: 'rec-1',
        workspaceId: 'ws-1',
        name: 'Carbonara',
        portions: Decimal.one,
        lines: [
          RecipeLine(
            id: 'line-e',
            ingredientId: eggs.id,
            quantity: Quantity.parse('2', Unit.piece),
          ),
        ],
        createdAt: clock.nowUtc(),
        updatedAt: clock.nowUtc(),
      );
      await recipeRepo.save(recipe);

      final result = await useCase(
        recipe: recipe,
        recipeLineId: 'line-e',
        ingredient: eggs,
        ingredientsById: {eggs.id: eggs},
        purchases: [purchase],
        currency: 'EUR',
        name: 'Free-range eggs',
        quantity: Quantity.parse('3', Unit.piece),
        yieldRate: Percentage.hundred,
        unitPrice: Money.parse('0.25', 'EUR'),
        priceUnit: Unit.piece,
        priceChanged: false,
      );

      expect(result.isOk, isTrue);
      expect(
        result.valueOrNull!.lines.single.quantity,
        Quantity.parse('3', Unit.piece),
      );
      expect(
        (await purchaseRepo.findById('pur-1'))!.lines.single.totalPrice,
        Money.parse('7.50', 'EUR'),
      );
    });

    test(
      'validates missing line, blank name, bad units, and negative price',
      () async {
        final pasta = Ingredient(
          id: 'ing-pasta',
          workspaceId: 'ws-1',
          name: 'Spaghetti',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        final recipe = Recipe(
          id: 'rec-1',
          workspaceId: 'ws-1',
          name: 'Carbonara',
          portions: Decimal.one,
          lines: [
            RecipeLine(
              id: 'line-1',
              ingredientId: pasta.id,
              quantity: Quantity.parse('100', Unit.gram),
            ),
          ],
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );

        final missingLine = await useCase(
          recipe: recipe,
          recipeLineId: 'missing',
          ingredient: pasta,
          ingredientsById: {pasta.id: pasta},
          purchases: const [],
          currency: 'EUR',
          name: 'Spaghetti',
          quantity: Quantity.parse('100', Unit.gram),
          yieldRate: Percentage.hundred,
          priceUnit: Unit.kilogram,
          priceChanged: false,
        );
        expect(missingLine.failureOrNull, isA<NotFoundFailure>());

        final invalid = await useCase(
          recipe: recipe,
          recipeLineId: 'line-1',
          ingredient: pasta,
          ingredientsById: {pasta.id: pasta},
          purchases: const [],
          currency: 'EUR',
          name: '   ',
          quantity: Quantity.parse('0', Unit.litre),
          yieldRate: Percentage.parsePercent('0'),
          unitPrice: Money.parse('-2', 'USD'),
          priceUnit: Unit.piece,
          priceChanged: true,
        );
        final failure = invalid.failureOrNull! as ValidationFailure;
        expect(
          failure.codes,
          containsAll([
            ValidationCode.nameRequired,
            ValidationCode.quantityNotPositive,
            ValidationCode.unitDimensionMismatch,
            ValidationCode.percentageOutOfRange,
            ValidationCode.priceNegative,
            ValidationCode.currencyMismatch,
          ]),
        );
      },
    );
  });
}
