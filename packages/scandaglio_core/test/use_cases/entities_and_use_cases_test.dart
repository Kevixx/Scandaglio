import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:test/test.dart';

import '../helpers/builders.dart';

void main() {
  group('SaveIngredient & DeleteIngredient', () {
    late InMemoryIngredientRepository repository;
    late InMemoryRecipeRepository recipeRepository;
    late InMemoryPurchaseRepository purchaseRepository;
    late FakeClock clock;
    late SequentialIdGenerator ids;
    late SaveIngredient saveIngredient;
    late DeleteIngredient deleteIngredient;

    setUp(() {
      repository = InMemoryIngredientRepository();
      recipeRepository = InMemoryRecipeRepository();
      purchaseRepository = InMemoryPurchaseRepository();
      clock = FakeClock(kTestNow);
      ids = SequentialIdGenerator(prefix: 'ing');
      saveIngredient = SaveIngredient(
        repository: repository,
        clock: clock,
        ids: ids,
      );
      deleteIngredient = DeleteIngredient(
        repository: repository,
        recipes: recipeRepository,
        purchases: purchaseRepository,
        clock: clock,
      );
    });

    tearDown(() async {
      await repository.dispose();
      await recipeRepository.dispose();
      await purchaseRepository.dispose();
    });

    test(
      'creates an ingredient trimming text and setting timestamps',
      () async {
        final result = await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: '  Guanciale  ',
          category: '  Cured meat  ',
          dimension: Dimension.mass,
          yieldRate: Percentage.parsePercent('90'),
        );

        final saved = result.valueOrNull!;
        expect(saved.id, 'ing-1');
        expect(saved.name, 'Guanciale');
        expect(saved.category, 'Cured meat');
        expect(saved.yieldRate, Percentage.parsePercent('90'));
        expect(saved.densityGPerMl, isNull);
        expect(saved.gramsPerPiece, isNull);
        expect(saved.createdAt, kTestNow);
        expect(saved.updatedAt, kTestNow);
        expect(saved.isDeleted, isFalse);
        expect(saved.toString(), contains('Guanciale'));
        expect(await repository.findById('ing-1'), saved);
        expect(saved.hashCode, (await repository.findById('ing-1')).hashCode);
      },
    );

    test(
      'saves and validates density (g/ml) and weight per piece (g/pc)',
      () async {
        final ok = (await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: 'Olive oil',
          dimension: Dimension.volume,
          yieldRate: Percentage.hundred,
          densityGPerMl: Decimal.parse('0.91'),
          gramsPerPiece: Decimal.parse('15'),
        )).valueOrNull!;
        expect(ok.densityGPerMl, Decimal.parse('0.91'));
        expect(ok.gramsPerPiece, Decimal.parse('15'));

        final badDensity = await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: 'Oil',
          dimension: Dimension.volume,
          yieldRate: Percentage.hundred,
          densityGPerMl: Decimal.zero,
        );
        expect(
          (badDensity.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.conversionFactorNotPositive],
        );

        final badPiece = await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: 'Egg',
          dimension: Dimension.count,
          yieldRate: Percentage.hundred,
          gramsPerPiece: Decimal.parse('-5'),
        );
        expect(
          (badPiece.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.conversionFactorNotPositive],
        );

        final badPrice = await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: 'Flour',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          defaultUnitCost: Money.parse('-1', 'USD'),
          currency: 'EUR',
        );
        expect(
          (badPrice.failureOrNull! as ValidationFailure).codes,
          containsAll([
            ValidationCode.priceNegative,
            ValidationCode.currencyMismatch,
          ]),
        );
      },
    );

    test('updates an existing ingredient preserving createdAt', () async {
      final created = (await saveIngredient(
        workspaceId: kTestWorkspaceId,
        name: 'Guanciale',
        dimension: Dimension.mass,
        yieldRate: Percentage.parsePercent('90'),
      )).valueOrNull!;

      clock.advance(const Duration(hours: 2));
      final updated = (await saveIngredient(
        id: created.id,
        workspaceId: kTestWorkspaceId,
        name: 'Guanciale stagionato',
        dimension: Dimension.mass,
        yieldRate: Percentage.parsePercent('88'),
      )).valueOrNull!;

      expect(updated.createdAt, kTestNow);
      expect(updated.updatedAt, kTestNow.add(const Duration(hours: 2)));
      expect(updated.name, 'Guanciale stagionato');
    });

    test(
      'rejects empty name and out-of-range yield (0 %, >100 %, <0 %)',
      () async {
        for (final yieldPercent in ['0', '-5', '100.1']) {
          final result = await saveIngredient(
            workspaceId: kTestWorkspaceId,
            name: '   ',
            dimension: Dimension.mass,
            yieldRate: Percentage.parsePercent(yieldPercent),
          );

          final failure = result.failureOrNull! as ValidationFailure;
          expect(
            failure.codes,
            containsAll([
              ValidationCode.nameRequired,
              ValidationCode.yieldOutOfRange,
            ]),
          );
        }
      },
    );

    test(
      'returns NotFoundFailure when updating or deleting unknown id',
      () async {
        final updateResult = await saveIngredient(
          id: 'missing',
          workspaceId: kTestWorkspaceId,
          name: 'Salt',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
        );
        expect(updateResult.failureOrNull, isA<NotFoundFailure>());

        final deleteResult = await deleteIngredient('missing');
        expect(deleteResult.failureOrNull, isA<NotFoundFailure>());
      },
    );

    test('deletes ingredient without removing it from findById', () async {
      final created = (await saveIngredient(
        workspaceId: kTestWorkspaceId,
        name: 'Butter',
        dimension: Dimension.mass,
        yieldRate: Percentage.hundred,
      )).valueOrNull!;

      clock.advance(const Duration(minutes: 10));
      final deleted = (await deleteIngredient(created.id)).valueOrNull!;

      expect(deleted.isDeleted, isTrue);
      expect(deleted.deletedAt, kTestNow.add(const Duration(minutes: 10)));
      expect(await repository.watchAll(kTestWorkspaceId).first, isEmpty);
      expect(
        await repository.watchAll(kTestWorkspaceId, includeDeleted: true).first,
        [deleted],
      );
    });

    test(
      'blocks deleting an ingredient still used in recipes or purchases',
      () async {
        final used = (await saveIngredient(
          workspaceId: kTestWorkspaceId,
          name: 'Spaghetti',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
        )).valueOrNull!;

        await recipeRepository.save(
          aRecipe().withName('Carbonara').withLines([
            RecipeLine(
              id: 'rl-1',
              ingredientId: used.id,
              quantity: Quantity.parse('100', Unit.gram),
            ),
          ]).build(),
        );
        await purchaseRepository.save(
          aPurchase().withLines([
            PurchaseLine(
              id: 'pl-1',
              ingredientId: used.id,
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('2.40', kTestCurrency),
            ),
          ]).build(),
        );

        final result = await deleteIngredient(used.id);
        final failure = result.failureOrNull! as IngredientInUseFailure;
        expect(failure.recipeNames, ['Carbonara']);
        expect(failure.purchaseCount, 1);
        expect((await repository.findById(used.id))!.isDeleted, isFalse);
      },
    );
  });

  group('SavePurchase & DeletePurchase', () {
    late InMemoryPurchaseRepository repository;
    late FakeClock clock;
    late SequentialIdGenerator ids;
    late SavePurchase savePurchase;
    late DeletePurchase deletePurchase;
    late Map<String, Ingredient> ingredients;

    setUp(() {
      repository = InMemoryPurchaseRepository();
      clock = FakeClock(kTestNow);
      ids = SequentialIdGenerator(prefix: 'pur');
      savePurchase = SavePurchase(
        repository: repository,
        clock: clock,
        ids: ids,
      );
      deletePurchase = DeletePurchase(repository: repository, clock: clock);
      final milk = anIngredient()
          .withId('milk')
          .withName('Milk')
          .withDimension(Dimension.volume)
          .build();
      ingredients = {'milk': milk};
    });

    tearDown(() => repository.dispose());

    test('computes pack quantity, unit cost and shopping list total', () async {
      final result = await savePurchase(
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        purchasedAt: kTestNow,
        supplier: '  Latteria  ',
        note: '  Morning delivery  ',
        ingredientsById: ingredients,
        lines: [
          PurchaseLineInput(
            ingredientId: 'milk',
            packCount: Decimal.fromInt(6),
            packSize: Quantity.parse('1', Unit.litre),
            totalPrice: Money.parse('12.00', kTestCurrency),
          ),
        ],
      );

      final purchase = result.valueOrNull!;
      expect(purchase.supplier, 'Latteria');
      expect(purchase.note, 'Morning delivery');
      expect(purchase.total, Money.parse('12.00', kTestCurrency));
      expect(
        purchase.lines.single.totalQuantity,
        Quantity.parse('6000', Unit.millilitre),
      );
      expect(
        purchase.lines.single.unitCost,
        Money.parse('0.002', kTestCurrency),
      );
      expect(
        purchase.hashCode,
        (await repository.findById(purchase.id)).hashCode,
      );
    });

    test(
      'validates lines, dimensions, quantities, prices and currency',
      () async {
        final emptyResult = await savePurchase(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          purchasedAt: kTestNow,
          ingredientsById: ingredients,
          lines: const [],
        );
        expect(
          (emptyResult.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.linesRequired],
        );

        final badLine = await savePurchase(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          purchasedAt: kTestNow,
          ingredientsById: ingredients,
          lines: [
            PurchaseLineInput(
              ingredientId: 'missing',
              packCount: Decimal.zero,
              packSize: Quantity.parse('-1', Unit.gram),
              totalPrice: Money.parse('-5', 'USD'),
            ),
            PurchaseLineInput(
              ingredientId: 'milk',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('2', kTestCurrency),
            ),
          ],
        );
        expect(
          (badLine.failureOrNull! as ValidationFailure).codes,
          containsAll([
            ValidationCode.unknownIngredient,
            ValidationCode.unitDimensionMismatch,
            ValidationCode.quantityNotPositive,
            ValidationCode.priceNegative,
            ValidationCode.currencyMismatch,
          ]),
        );
      },
    );

    test('updates and deletes a purchase', () async {
      final created = (await savePurchase(
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        purchasedAt: kTestNow,
        ingredientsById: ingredients,
        lines: [
          PurchaseLineInput(
            ingredientId: 'milk',
            packCount: Decimal.one,
            packSize: Quantity.parse('1', Unit.litre),
            totalPrice: Money.parse('2.00', kTestCurrency),
          ),
        ],
      )).valueOrNull!;

      clock.advance(const Duration(hours: 1));
      final updated = (await savePurchase(
        id: created.id,
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        purchasedAt: kTestNow,
        ingredientsById: ingredients,
        lines: [
          PurchaseLineInput(
            id: created.lines.single.id,
            ingredientId: 'milk',
            packCount: Decimal.fromInt(2),
            packSize: Quantity.parse('1', Unit.litre),
            totalPrice: Money.parse('3.80', kTestCurrency),
          ),
        ],
      )).valueOrNull!;
      expect(updated.createdAt, kTestNow);
      expect(updated.total, Money.parse('3.80', kTestCurrency));

      expect(
        (await savePurchase(
          id: 'nope',
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          purchasedAt: kTestNow,
          ingredientsById: ingredients,
          lines: [
            PurchaseLineInput(
              ingredientId: 'milk',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.litre),
              totalPrice: Money.parse('2.00', kTestCurrency),
            ),
          ],
        )).failureOrNull,
        isA<NotFoundFailure>(),
      );

      final deleted = (await deletePurchase(created.id)).valueOrNull!;
      expect(deleted.isDeleted, isTrue);
      expect(
        (await deletePurchase('nope')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });
  });

  group('SaveRecipe, DeleteRecipe & RecipeScaler', () {
    late InMemoryRecipeRepository repository;
    late FakeClock clock;
    late SequentialIdGenerator ids;
    late SaveRecipe saveRecipe;
    late DeleteRecipe deleteRecipe;
    late Map<String, Ingredient> ingredients;

    setUp(() {
      repository = InMemoryRecipeRepository();
      clock = FakeClock(kTestNow);
      ids = SequentialIdGenerator(prefix: 'rec');
      saveRecipe = SaveRecipe(
        repository: repository,
        clock: clock,
        ids: ids,
      );
      deleteRecipe = DeleteRecipe(repository: repository, clock: clock);
      ingredients = {
        'pasta': anIngredient().withId('pasta').withName('Spaghetti').build(),
      };
    });

    tearDown(() => repository.dispose());

    test('creates, updates, scales and deletes a recipe', () async {
      final created = (await saveRecipe(
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        name: '  Carbonara  ',
        portions: Decimal.fromInt(4),
        ingredientsById: ingredients,
        qFactor: Percentage.parsePercent('3'),
        targetFoodCost: Percentage.parsePercent('25'),
        menuPrice: Money.parse('12.00', kTestCurrency),
        notes: '  No cream  ',
        lines: [
          RecipeLineInput(
            ingredientId: 'pasta',
            quantity: Quantity.parse('400', Unit.gram),
          ),
        ],
      )).valueOrNull!;

      expect(created.name, 'Carbonara');
      expect(created.portions, Decimal.fromInt(4));
      expect(created.targetFoodCost, Percentage.parsePercent('25'));
      expect(
        created.effectiveTargetFoodCost(Percentage.parsePercent('30')),
        Percentage.parsePercent('25'),
      );
      expect(created.notes, 'No cream');
      expect(
        created.hashCode,
        (await repository.findById(created.id)).hashCode,
      );

      const scaler = RecipeScaler();
      final scaledToOne = scaler.scale(created, Decimal.one);
      expect(
        scaledToOne[created.lines.single.id],
        Quantity.parse('100', Unit.gram),
      );
      final scaledToTen = scaler.scale(created, Decimal.fromInt(10));
      expect(
        scaledToTen[created.lines.single.id],
        Quantity.parse('1000', Unit.gram),
      );

      clock.advance(const Duration(minutes: 5));
      final updated = (await saveRecipe(
        id: created.id,
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        name: 'Carbonara classica',
        portions: Decimal.one,
        ingredientsById: ingredients,
        lines: [
          RecipeLineInput(
            id: created.lines.single.id,
            ingredientId: 'pasta',
            quantity: Quantity.parse('100', Unit.gram),
          ),
        ],
      )).valueOrNull!;
      expect(updated.createdAt, kTestNow);
      expect(updated.name, 'Carbonara classica');
      expect(updated.targetFoodCost, isNull);
      expect(
        updated.effectiveTargetFoodCost(Percentage.parsePercent('30')),
        Percentage.parsePercent('30'),
      );

      final deleted = (await deleteRecipe(created.id)).valueOrNull!;
      expect(deleted.isDeleted, isTrue);
      expect(
        (await deleteRecipe('missing')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('rejects invalid recipe fields', () async {
      final result = await saveRecipe(
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        name: '',
        portions: Decimal.parse('0.5'),
        qFactor: Percentage.parsePercent('-1'),
        menuPrice: Money.parse('-2', 'USD'),
        ingredientsById: ingredients,
        lines: [
          RecipeLineInput(
            ingredientId: 'pasta',
            quantity: Quantity.parse('0', Unit.litre),
          ),
          RecipeLineInput(
            ingredientId: 'unknown',
            quantity: Quantity.parse('10', Unit.gram),
          ),
        ],
      );

      expect(
        (result.failureOrNull! as ValidationFailure).codes,
        containsAll([
          ValidationCode.nameRequired,
          ValidationCode.portionsTooSmall,
          ValidationCode.percentageOutOfRange,
          ValidationCode.priceNegative,
          ValidationCode.currencyMismatch,
          ValidationCode.unitDimensionMismatch,
          ValidationCode.quantityNotPositive,
          ValidationCode.unknownIngredient,
        ]),
      );

      final noLines = await saveRecipe(
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        name: 'Empty',
        portions: Decimal.one,
        ingredientsById: ingredients,
        lines: const [],
      );
      expect(
        (noLines.failureOrNull! as ValidationFailure).codes,
        [ValidationCode.linesRequired],
      );

      final missingUpdate = await saveRecipe(
        id: 'missing',
        workspaceId: kTestWorkspaceId,
        currency: kTestCurrency,
        name: 'Valid',
        portions: Decimal.one,
        ingredientsById: ingredients,
        lines: [
          RecipeLineInput(
            ingredientId: 'pasta',
            quantity: Quantity.parse('100', Unit.gram),
          ),
        ],
      );
      expect(missingUpdate.failureOrNull, isA<NotFoundFailure>());

      for (final badTarget in ['0', '-5', '100', '105']) {
        final badTargetRes = await saveRecipe(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          name: 'Valid',
          portions: Decimal.one,
          targetFoodCost: Percentage.parsePercent(badTarget),
          ingredientsById: ingredients,
          lines: [
            RecipeLineInput(
              ingredientId: 'pasta',
              quantity: Quantity.parse('100', Unit.gram),
            ),
          ],
        );
        expect(
          (badTargetRes.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.percentageOutOfRange],
        );
      }
    });

    test(
      'SaveRecipeWithIngredients auto-creates new ingredients and updates '
      'direct unit prices without partial writes on validation errors',
      () async {
        final ingRepo = InMemoryIngredientRepository();
        addTearDown(ingRepo.dispose);
        final saveIng = SaveIngredient(
          repository: ingRepo,
          clock: clock,
          ids: SequentialIdGenerator(prefix: 'auto'),
        );
        final quickSave = SaveRecipeWithIngredients(
          saveIngredient: saveIng,
          saveRecipe: saveRecipe,
        );

        final existingPasta = (await saveIng(
          workspaceId: kTestWorkspaceId,
          name: 'Spaghetti',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
        )).valueOrNull!;

        // Validation error leaves no orphan ingredients created.
        final bad = await quickSave(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          name: '',
          portions: Decimal.zero,
          qFactor: Percentage.parsePercent('-1'),
          targetFoodCost: Percentage.hundred,
          menuPrice: Money.parse('-1', 'USD'),
          existingIngredientsById: {existingPasta.id: existingPasta},
          lines: [
            QuickRecipeLineInput(
              ingredientName: '',
              quantity: Quantity.parse('0', Unit.gram),
              unitPrice: Money.parse('-2', 'USD'),
            ),
            QuickRecipeLineInput(
              ingredientId: existingPasta.id,
              ingredientName: 'Spaghetti',
              quantity: Quantity.parse('100', Unit.litre),
              unitPrice: Money.parse('2.40', kTestCurrency),
              priceUnit: Unit.litre,
            ),
            QuickRecipeLineInput(
              ingredientName: 'Brand New',
              quantity: Quantity.parse('100', Unit.gram),
              unitPrice: Money.parse('10', kTestCurrency),
              priceUnit: Unit.litre,
            ),
            QuickRecipeLineInput(
              ingredientName: 'brand new',
              quantity: Quantity.parse('50', Unit.millilitre),
            ),
          ],
        );
        expect(
          (bad.failureOrNull! as ValidationFailure).codes,
          containsAll([
            ValidationCode.nameRequired,
            ValidationCode.portionsTooSmall,
            ValidationCode.percentageOutOfRange,
            ValidationCode.priceNegative,
            ValidationCode.currencyMismatch,
            ValidationCode.unknownIngredient,
            ValidationCode.quantityNotPositive,
            ValidationCode.unitDimensionMismatch,
          ]),
        );
        expect((await ingRepo.watchAll(kTestWorkspaceId).first).length, 1);

        final noLines = await quickSave(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          name: 'Empty',
          portions: Decimal.one,
          existingIngredientsById: {existingPasta.id: existingPasta},
          lines: const [],
        );
        expect(
          (noLines.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.linesRequired],
        );

        // Valid quick save: reuses Spaghetti (updating its direct price) and
        // auto-creates Guanciale with €18/kg -> €0.018/g.
        final saved = (await quickSave(
          workspaceId: kTestWorkspaceId,
          currency: kTestCurrency,
          name: 'Carbonara Express',
          portions: Decimal.one,
          targetFoodCost: Percentage.parsePercent('28'),
          existingIngredientsById: {existingPasta.id: existingPasta},
          lines: [
            QuickRecipeLineInput(
              ingredientId: existingPasta.id,
              ingredientName: 'Spaghetti',
              quantity: Quantity.parse('100', Unit.gram),
              unitPrice: Money.parse('2.40', kTestCurrency),
              priceUnit: Unit.kilogram,
            ),
            QuickRecipeLineInput(
              ingredientName: 'Guanciale',
              quantity: Quantity.parse('40', Unit.gram),
              unitPrice: Money.parse('18.00', kTestCurrency),
              priceUnit: Unit.kilogram,
            ),
          ],
        )).valueOrNull!;

        expect(saved.lines.length, 2);
        final allIngs = await ingRepo.watchAll(kTestWorkspaceId).first;
        expect(allIngs.map((i) => i.name), ['Guanciale', 'Spaghetti']);
        expect(
          allIngs.firstWhere((i) => i.name == 'Guanciale').defaultUnitCost,
          Money.parse('0.018', kTestCurrency),
        );
        expect(
          allIngs.firstWhere((i) => i.name == 'Spaghetti').defaultUnitCost,
          Money.parse('0.0024', kTestCurrency),
        );
      },
    );
  });

  group('Workspace use cases', () {
    late InMemoryWorkspaceRepository repository;
    late FakeClock clock;
    late SequentialIdGenerator ids;

    setUp(() {
      repository = InMemoryWorkspaceRepository();
      clock = FakeClock(kTestNow);
      ids = SequentialIdGenerator(prefix: 'ws');
    });

    tearDown(() => repository.dispose());

    test('EnsureWorkspace creates Italian restaurant defaults once', () async {
      final ensure = EnsureWorkspace(
        repository: repository,
        clock: clock,
        ids: ids,
      );

      final first = await ensure(defaultName: 'My Kitchen');
      expect(first.name, 'My Kitchen');
      expect(first.currency, 'EUR');
      expect(first.vatRate, Percentage.parsePercent('10'));
      expect(first.targetFoodCost, Percentage.parsePercent('30'));
      expect(first.defaultQFactor, Percentage.parsePercent('3'));
      expect(first.costingMethod, CostingMethod.lastPrice);

      final second = await ensure(defaultName: 'Ignored');
      expect(second, equals(first));
      expect(second.hashCode, first.hashCode);
    });

    test('SaveWorkspaceSettings validates and updates settings', () async {
      final ensure = EnsureWorkspace(
        repository: repository,
        clock: clock,
        ids: ids,
      );
      final ws = await ensure(defaultName: 'Trattoria');
      final saveSettings = SaveWorkspaceSettings(
        repository: repository,
        clock: clock,
      );

      clock.advance(const Duration(hours: 1));
      final updated = (await saveSettings(
        id: ws.id,
        name: '  Osteria  ',
        currency: 'usd',
        vatRate: Percentage.parsePercent('8'),
        targetFoodCost: Percentage.parsePercent('28'),
        defaultQFactor: Percentage.parsePercent('4'),
        costingMethod: CostingMethod.weightedAverage,
      )).valueOrNull!;

      expect(updated.name, 'Osteria');
      expect(updated.currency, 'USD');
      expect(updated.costingMethod, CostingMethod.weightedAverage);
      expect(await repository.watch(ws.id).first, updated);

      final invalid = await saveSettings(
        id: ws.id,
        name: ' ',
        currency: 'EURO',
        vatRate: Percentage.parsePercent('-1'),
        targetFoodCost: Percentage.hundred,
        defaultQFactor: Percentage.parsePercent('101'),
        costingMethod: CostingMethod.lastPrice,
      );
      expect(
        (invalid.failureOrNull! as ValidationFailure).codes,
        containsAll([
          ValidationCode.nameRequired,
          ValidationCode.currencyInvalid,
          ValidationCode.percentageOutOfRange,
        ]),
      );

      final missing = await saveSettings(
        id: 'missing',
        name: 'Valid',
        currency: 'EUR',
        vatRate: Percentage.parsePercent('10'),
        targetFoodCost: Percentage.parsePercent('30'),
        defaultQFactor: Percentage.parsePercent('3'),
        costingMethod: CostingMethod.lastPrice,
      );
      expect(missing.failureOrNull, isA<NotFoundFailure>());

      expect(CostingMethod.tryParse('lastPrice'), CostingMethod.lastPrice);
      expect(
        CostingMethod.tryParse('weightedAverage'),
        CostingMethod.weightedAverage,
      );
      expect(CostingMethod.tryParse('fifo'), isNull);
    });
  });
}
