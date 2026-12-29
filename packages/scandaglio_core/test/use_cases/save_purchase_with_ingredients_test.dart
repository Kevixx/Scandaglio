import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:test/test.dart';

void main() {
  const wsId = 'ws-1';
  late FakeClock clock;
  late SequentialIdGenerator ids;
  late InMemoryIngredientRepository ingredientRepo;
  late InMemoryPurchaseRepository purchaseRepo;
  late SavePurchaseWithIngredients useCase;

  setUp(() {
    clock = FakeClock(DateTime.utc(2026, 12, 29, 10));
    ids = SequentialIdGenerator();
    ingredientRepo = InMemoryIngredientRepository();
    purchaseRepo = InMemoryPurchaseRepository();
    useCase = SavePurchaseWithIngredients(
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
    );
  });

  group('SavePurchaseWithIngredients', () {
    test(
      'auto-creates newly typed ingredients and reuses existing matches',
      () async {
        final existing = Ingredient(
          id: 'ing-existing',
          workspaceId: wsId,
          name: 'Spaghetti',
          category: 'Pasta',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await ingredientRepo.save(existing);

        final result = await useCase(
          workspaceId: wsId,
          currency: 'EUR',
          purchasedAt: clock.nowUtc(),
          supplier: 'Local Market',
          existingIngredientsById: {existing.id: existing},
          lines: [
            QuickPurchaseLineInput(
              ingredientName: '  Fresh Basil  ',
              packCount: Decimal.fromInt(2),
              packSize: Quantity.parse('100', Unit.gram),
              totalPrice: Money.parse('4.00', 'EUR'),
            ),
            QuickPurchaseLineInput(
              ingredientName: 'fresh basil',
              packCount: Decimal.one,
              packSize: Quantity.parse('0.5', Unit.kilogram),
              totalPrice: Money.parse('8.00', 'EUR'),
            ),
            QuickPurchaseLineInput(
              ingredientName: 'spaghetti',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('2.40', 'EUR'),
            ),
          ],
        );

        expect(result.isOk, isTrue);
        final purchase = result.valueOrNull!;
        expect(purchase.lines, hasLength(3));
        // Both Fresh Basil lines point to the single newly created ingredient.
        expect(
          purchase.lines[0].ingredientId,
          purchase.lines[1].ingredientId,
        );
        expect(purchase.lines[2].ingredientId, existing.id);

        final allIngredients = await ingredientRepo.watchAll(wsId).first;
        expect(allIngredients, hasLength(2));
        final basil = allIngredients.firstWhere((i) => i.name == 'Fresh Basil');
        expect(basil.dimension, Dimension.mass);
        expect(basil.yieldRate, Percentage.hundred);
      },
    );

    test(
      'rejects invalid lines before creating ingredients (no partial writes)',
      () async {
        final existing = Ingredient(
          id: 'ing-mass',
          workspaceId: wsId,
          name: 'Flour',
          dimension: Dimension.mass,
          yieldRate: Percentage.hundred,
          createdAt: clock.nowUtc(),
          updatedAt: clock.nowUtc(),
        );
        await ingredientRepo.save(existing);

        final result = await useCase(
          workspaceId: wsId,
          currency: 'EUR',
          purchasedAt: clock.nowUtc(),
          existingIngredientsById: {existing.id: existing},
          lines: [
            QuickPurchaseLineInput(
              ingredientName: 'Should Not Be Created',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.litre),
              totalPrice: Money.parse('3.00', 'EUR'),
            ),
            QuickPurchaseLineInput(
              ingredientId: existing.id,
              ingredientName: 'Flour',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.litre),
              totalPrice: Money.parse('2.00', 'EUR'),
            ),
          ],
        );

        expect(
          (result.failureOrNull! as ValidationFailure).codes,
          [ValidationCode.unitDimensionMismatch],
        );
        final allIngredients = await ingredientRepo.watchAll(wsId).first;
        expect(allIngredients, hasLength(1));
      },
    );

    test(
      'validates empty names, duplicate new-name dimension mismatch, '
      'quantities, negative prices, and currency mismatch',
      () async {
        final result = await useCase(
          workspaceId: wsId,
          currency: 'EUR',
          purchasedAt: clock.nowUtc(),
          existingIngredientsById: const {},
          lines: [
            QuickPurchaseLineInput(
              ingredientName: '   ',
              packCount: Decimal.zero,
              packSize: Quantity.parse('0', Unit.gram),
              totalPrice: Money.parse('-1.00', 'USD'),
            ),
            QuickPurchaseLineInput(
              ingredientName: 'Oil',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.litre),
              totalPrice: Money.parse('9.00', 'EUR'),
            ),
            QuickPurchaseLineInput(
              ingredientName: 'oil',
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('9.00', 'EUR'),
            ),
          ],
        );

        expect(
          (result.failureOrNull! as ValidationFailure).codes,
          containsAll([
            ValidationCode.unknownIngredient,
            ValidationCode.quantityNotPositive,
            ValidationCode.priceNegative,
            ValidationCode.currencyMismatch,
            ValidationCode.unitDimensionMismatch,
          ]),
        );
      },
    );
  });
}
