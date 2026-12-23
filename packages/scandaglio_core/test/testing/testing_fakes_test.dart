import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:test/test.dart';

import '../helpers/builders.dart';

void main() {
  group('In-memory repositories & test helpers', () {
    test('FakeClock sets explicit UTC instant', () {
      final clock = FakeClock(kTestNow);
      final target = DateTime.utc(2027, 1, 15, 8);
      clock.set(target);
      expect(clock.nowUtc(), target);
    });

    test('Percentage comparison operators work across boundaries', () {
      final p10 = Percentage.parsePercent('10');
      final p20 = Percentage.parsePercent('20');
      expect(p10 < p20, isTrue);
      expect(p10 <= p10, isTrue);
      expect(p20 > p10, isTrue);
      expect(p20 >= p20, isTrue);
    });

    test('StockCalculator returns zero for unpurchased ingredients', () {
      final oliveOil = anIngredient()
          .withId('oil')
          .withDimension(Dimension.volume)
          .build();
      final stock = const StockCalculator().availableEp(
        history: PurchaseHistory(const []),
        ingredientsById: {'oil': oliveOil},
      );
      expect(stock['oil'], Quantity.zero(Dimension.volume));
    });

    test('Entity equality and copyWith preserve values', () {
      final p1 = aPurchase().build();
      final p2 = aPurchase().build();
      expect(p1, equals(p2));
      expect(p1.lines.single, equals(p2.lines.single));

      final r1 = aRecipe().build();
      final r2 = aRecipe().build();
      expect(r1, equals(r2));
      expect(r1.lines.single, equals(r2.lines.single));

      final ws = Workspace(
        id: 'ws-1',
        name: 'Kitchen',
        currency: 'EUR',
        vatRate: Percentage.parsePercent('10'),
        targetFoodCost: Percentage.parsePercent('30'),
        defaultQFactor: Percentage.parsePercent('3'),
        costingMethod: CostingMethod.lastPrice,
        createdAt: kTestNow,
        updatedAt: kTestNow,
      );
      expect(ws.copyWith(), equals(ws));
    });

    test(
      'InMemoryIngredientRepository sorts by name and emits updates',
      () async {
        final b = anIngredient().withId('b').withName('Basil').build();
        final a = anIngredient().withId('a').withName('Anchovy').build();
        final repo = InMemoryIngredientRepository([b]);

        final emissions = <List<Ingredient>>[];
        final sub = repo.watchAll(kTestWorkspaceId).listen(emissions.add);
        await Future<void>.delayed(Duration.zero);
        await repo.save(a);
        await Future<void>.delayed(Duration.zero);

        expect(emissions.first, [b]);
        expect(emissions.last, [a, b]);

        await sub.cancel();
        await repo.dispose();
      },
    );

    test(
      'InMemoryPurchaseRepository sorts newest first and filters deleted',
      () async {
        final older = aPurchase().withId('p-old').build();
        final newer = Purchase(
          id: 'p-new',
          workspaceId: kTestWorkspaceId,
          purchasedAt: kTestNow.add(const Duration(days: 1)),
          currency: kTestCurrency,
          lines: older.lines,
          createdAt: kTestNow,
          updatedAt: kTestNow,
        );
        final sameDateLater = Purchase(
          id: 'p-same',
          workspaceId: kTestWorkspaceId,
          purchasedAt: kTestNow,
          currency: kTestCurrency,
          lines: older.lines,
          createdAt: kTestNow.add(const Duration(minutes: 5)),
          updatedAt: kTestNow,
        );
        final repo = InMemoryPurchaseRepository([older]);

        final emissions = <List<Purchase>>[];
        final sub = repo.watchAll(kTestWorkspaceId).listen(emissions.add);
        await Future<void>.delayed(Duration.zero);
        await repo.save(newer);
        await repo.save(sameDateLater);
        await repo.save(older.markDeleted(kTestNow));
        await Future<void>.delayed(Duration.zero);

        expect(emissions.last.map((p) => p.id), ['p-new', 'p-same']);
        expect(
          (await repo.watchAll(kTestWorkspaceId, includeDeleted: true).first)
              .map((p) => p.id),
          ['p-new', 'p-same', 'p-old'],
        );

        await sub.cancel();
        await repo.dispose();
      },
    );

    test(
      'InMemoryRecipeRepository sorts by name and filters deleted',
      () async {
        final r2 = aRecipe().withName('Risotto').build();
        final r1 = Recipe(
          id: 'rec-2',
          workspaceId: kTestWorkspaceId,
          name: 'Amatriciana',
          portions: Decimal.one,
          lines: r2.lines,
          createdAt: kTestNow,
          updatedAt: kTestNow,
        );
        final repo = InMemoryRecipeRepository([r2]);

        final emissions = <List<Recipe>>[];
        final sub = repo.watchAll(kTestWorkspaceId).listen(emissions.add);
        await Future<void>.delayed(Duration.zero);
        await repo.save(r1);
        await repo.save(r2.markDeleted(kTestNow));
        await Future<void>.delayed(Duration.zero);

        expect(emissions.last, [r1]);
        expect(
          (await repo.watchAll(kTestWorkspaceId, includeDeleted: true).first)
              .map((r) => r.name),
          ['Amatriciana', 'Risotto'],
        );

        await sub.cancel();
        await repo.dispose();
      },
    );

    test('InMemoryWorkspaceRepository emits updates on watch', () async {
      final ws = Workspace(
        id: 'ws-1',
        name: 'A',
        currency: 'EUR',
        vatRate: Percentage.parsePercent('10'),
        targetFoodCost: Percentage.parsePercent('30'),
        defaultQFactor: Percentage.parsePercent('3'),
        costingMethod: CostingMethod.lastPrice,
        createdAt: kTestNow,
        updatedAt: kTestNow,
      );
      final repo = InMemoryWorkspaceRepository([ws]);
      final emissions = <Workspace?>[];
      final sub = repo.watch('ws-1').listen(emissions.add);
      await Future<void>.delayed(Duration.zero);
      await repo.save(ws.copyWith(name: 'B'));
      await Future<void>.delayed(Duration.zero);

      expect(emissions.first?.name, 'A');
      expect(emissions.last?.name, 'B');

      await sub.cancel();
      await repo.dispose();
    });
  });
}
