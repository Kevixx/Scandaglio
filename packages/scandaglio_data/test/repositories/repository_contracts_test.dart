import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

final _now = DateTime.utc(2026, 12, 22, 12);

Workspace _workspace({String id = 'ws-1', String name = 'Osteria'}) =>
    Workspace(
      id: id,
      name: name,
      currency: 'EUR',
      vatRate: Percentage.parsePercent('10'),
      targetFoodCost: Percentage.parsePercent('30'),
      defaultQFactor: Percentage.parsePercent('3'),
      costingMethod: CostingMethod.lastPrice,
      createdAt: _now,
      updatedAt: _now,
    );

Ingredient _ingredient({
  required String id,
  required String name,
  String workspaceId = 'ws-1',
  Dimension dimension = Dimension.mass,
  String yieldPercent = '100',
  Money? defaultUnitCost,
  Decimal? densityGPerMl,
  Decimal? gramsPerPiece,
  DateTime? deletedAt,
}) => Ingredient(
  id: id,
  workspaceId: workspaceId,
  name: name,
  category: 'Pantry',
  dimension: dimension,
  yieldRate: Percentage.parsePercent(yieldPercent),
  defaultUnitCost: defaultUnitCost,
  densityGPerMl: densityGPerMl,
  gramsPerPiece: gramsPerPiece,
  createdAt: _now,
  updatedAt: _now,
  deletedAt: deletedAt,
);

/// Shared Liskov contract suite for [WorkspaceRepository].
void workspaceRepositoryContract(
  String label,
  Future<({WorkspaceRepository repo, Future<void> Function() dispose})>
  Function()
  create,
) {
  group('WorkspaceRepository contract ($label)', () {
    test('returns null when empty and persists updates reactively', () async {
      final ctx = await create();
      addTearDown(ctx.dispose);

      expect(await ctx.repo.findFirst(), isNull);
      expect(await ctx.repo.findById('ws-1'), isNull);

      final first = _workspace();
      await ctx.repo.save(first);
      expect(await ctx.repo.findFirst(), first);
      expect(await ctx.repo.findById('ws-1'), first);

      final updated = first.copyWith(
        name: 'Trattoria',
        costingMethod: CostingMethod.weightedAverage,
        updatedAt: _now.add(const Duration(hours: 1)),
      );
      await ctx.repo.save(updated);
      expect(await ctx.repo.watch('ws-1').first, updated);
    });
  });
}

/// Shared Liskov contract suite for [IngredientRepository].
void ingredientRepositoryContract(
  String label,
  Future<({IngredientRepository repo, Future<void> Function() dispose})>
  Function()
  create,
) {
  group('IngredientRepository contract ($label)', () {
    test('saves, sorts by name, scopes by workspace, soft-deletes', () async {
      final ctx = await create();
      addTearDown(ctx.dispose);

      final basil = _ingredient(
        id: 'i-2',
        name: 'Basil',
        defaultUnitCost: Money.parse('0.015', 'EUR'),
        densityGPerMl: Decimal.parse('0.91'),
        gramsPerPiece: Decimal.parse('12'),
      );
      final anchovy = _ingredient(id: 'i-1', name: 'anchovy');
      final otherWs = _ingredient(
        id: 'i-3',
        name: 'Arugula',
        workspaceId: 'ws-2',
      );
      await ctx.repo.save(basil);
      await ctx.repo.save(anchovy);
      await ctx.repo.save(otherWs);

      expect(await ctx.repo.watchAll('ws-1').first, [anchovy, basil]);
      expect(await ctx.repo.findById('i-2'), basil);

      final deleted = basil.markDeleted(_now.add(const Duration(minutes: 5)));
      await ctx.repo.save(deleted);

      expect(await ctx.repo.watchAll('ws-1').first, [anchovy]);
      expect(
        await ctx.repo.watchAll('ws-1', includeDeleted: true).first,
        [anchovy, deleted],
      );
      expect(await ctx.repo.findById('i-2'), deleted);
    });
  });
}

/// Shared Liskov contract suite for [PurchaseRepository].
void purchaseRepositoryContract(
  String label,
  Future<({PurchaseRepository repo, Future<void> Function() dispose})>
  Function()
  create,
) {
  group('PurchaseRepository contract ($label)', () {
    test(
      'saves lines in order, replaces lines on edit, soft-deletes',
      () async {
        final ctx = await create();
        addTearDown(ctx.dispose);

        final older = Purchase(
          id: 'p-1',
          workspaceId: 'ws-1',
          purchasedAt: _now,
          currency: 'EUR',
          supplier: 'Metro',
          note: 'Weekly',
          lines: [
            PurchaseLine(
              id: 'pl-1',
              ingredientId: 'ing-1',
              packCount: Decimal.fromInt(2),
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('4.80', 'EUR'),
            ),
            PurchaseLine(
              id: 'pl-2',
              ingredientId: 'ing-2',
              packCount: Decimal.one,
              packSize: Quantity.parse('30', Unit.piece),
              totalPrice: Money.parse('7.50', 'EUR'),
            ),
          ],
          createdAt: _now,
          updatedAt: _now,
        );
        final newer = Purchase(
          id: 'p-2',
          workspaceId: 'ws-1',
          purchasedAt: _now.add(const Duration(days: 1)),
          currency: 'EUR',
          lines: [
            PurchaseLine(
              id: 'pl-3',
              ingredientId: 'ing-1',
              packCount: Decimal.one,
              packSize: Quantity.parse('500', Unit.gram),
              totalPrice: Money.parse('1.30', 'EUR'),
            ),
          ],
          createdAt: _now,
          updatedAt: _now,
        );

        await ctx.repo.save(older);
        await ctx.repo.save(newer);

        final listed = await ctx.repo.watchAll('ws-1').first;
        expect(listed.map((p) => p.id), ['p-2', 'p-1']);
        expect((await ctx.repo.findAll('ws-1')).map((p) => p.id), [
          'p-2',
          'p-1',
        ]);
        expect(await ctx.repo.findById('p-1'), older);
        expect(await ctx.repo.findById('missing'), isNull);

        // Edit p-1 to remove pl-2 and update pl-1.
        final edited = Purchase(
          id: 'p-1',
          workspaceId: 'ws-1',
          purchasedAt: _now,
          currency: 'EUR',
          supplier: 'Metro',
          lines: [
            PurchaseLine(
              id: 'pl-1',
              ingredientId: 'ing-1',
              packCount: Decimal.fromInt(3),
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('7.20', 'EUR'),
            ),
          ],
          createdAt: _now,
          updatedAt: _now.add(const Duration(hours: 2)),
        );
        await ctx.repo.save(edited);
        expect(await ctx.repo.findById('p-1'), edited);

        // Delete p-2.
        final deleted = newer.markDeleted(_now.add(const Duration(hours: 3)));
        await ctx.repo.save(deleted);
        expect((await ctx.repo.watchAll('ws-1').first).map((p) => p.id), [
          'p-1',
        ]);
        expect(
          (await ctx.repo.watchAll('ws-1', includeDeleted: true).first).map(
            (p) => p.id,
          ),
          ['p-2', 'p-1'],
        );
      },
    );
  });
}

/// Shared Liskov contract suite for [RecipeRepository].
void recipeRepositoryContract(
  String label,
  Future<({RecipeRepository repo, Future<void> Function() dispose})> Function()
  create,
) {
  group('RecipeRepository contract ($label)', () {
    test('saves optional pricing/Q-factor, replaces lines, deletes', () async {
      final ctx = await create();
      addTearDown(ctx.dispose);

      final risotto = Recipe(
        id: 'r-2',
        workspaceId: 'ws-1',
        name: 'Risotto',
        portions: Decimal.fromInt(4),
        qFactor: Percentage.parsePercent('3'),
        targetFoodCost: Percentage.parsePercent('26.5'),
        menuPrice: Money.parse('14.50', 'EUR'),
        notes: 'Carnaroli',
        lines: [
          RecipeLine(
            id: 'rl-1',
            ingredientId: 'ing-1',
            quantity: Quantity.parse('320', Unit.gram),
          ),
          RecipeLine(
            id: 'rl-2',
            ingredientId: 'ing-2',
            quantity: Quantity.parse('2', Unit.piece),
          ),
        ],
        createdAt: _now,
        updatedAt: _now,
      );
      final amatriciana = Recipe(
        id: 'r-1',
        workspaceId: 'ws-1',
        name: 'Amatriciana',
        portions: Decimal.one,
        lines: [
          RecipeLine(
            id: 'rl-3',
            ingredientId: 'ing-1',
            quantity: Quantity.parse('100', Unit.gram),
          ),
        ],
        createdAt: _now,
        updatedAt: _now,
      );

      await ctx.repo.save(risotto);
      await ctx.repo.save(amatriciana);

      final all = await ctx.repo.watchAll('ws-1').first;
      expect(all.map((r) => r.name), ['Amatriciana', 'Risotto']);
      expect((await ctx.repo.findAll('ws-1')).map((r) => r.name), [
        'Amatriciana',
        'Risotto',
      ]);
      expect(await ctx.repo.findById('r-2'), risotto);
      expect(await ctx.repo.findById('missing'), isNull);

      // Update lines on risotto (remove rl-2).
      final edited = Recipe(
        id: 'r-2',
        workspaceId: 'ws-1',
        name: 'Risotto',
        portions: Decimal.fromInt(4),
        lines: [risotto.lines.first],
        createdAt: _now,
        updatedAt: _now.add(const Duration(hours: 1)),
      );
      await ctx.repo.save(edited);
      expect(await ctx.repo.findById('r-2'), edited);

      // Delete amatriciana.
      final deleted = amatriciana.markDeleted(
        _now.add(const Duration(hours: 2)),
      );
      await ctx.repo.save(deleted);
      expect(
        (await ctx.repo.watchAll('ws-1').first).map((r) => r.id),
        ['r-2'],
      );
      expect(
        (await ctx.repo.watchAll('ws-1', includeDeleted: true).first).map(
          (r) => r.id,
        ),
        ['r-1', 'r-2'],
      );
    });
  });
}

Future<ScandaglioDatabase> _seededDb() async {
  final db = ScandaglioDatabase(NativeDatabase.memory());
  final wsRepo = DriftWorkspaceRepository(db.workspaceDao);
  await wsRepo.save(_workspace());
  await wsRepo.save(_workspace(id: 'ws-2', name: 'Other'));
  final ingRepo = DriftIngredientRepository(db.ingredientDao);
  await ingRepo.save(_ingredient(id: 'ing-1', name: 'Spaghetti'));
  await ingRepo.save(
    _ingredient(id: 'ing-2', name: 'Eggs', dimension: Dimension.count),
  );
  return db;
}

void main() {
  workspaceRepositoryContract('InMemory', () async {
    final repo = InMemoryWorkspaceRepository();
    return (repo: repo, dispose: repo.dispose);
  });
  workspaceRepositoryContract('Drift', () async {
    final db = ScandaglioDatabase(NativeDatabase.memory());
    return (repo: DriftWorkspaceRepository(db.workspaceDao), dispose: db.close);
  });

  ingredientRepositoryContract('InMemory', () async {
    final repo = InMemoryIngredientRepository();
    return (repo: repo, dispose: repo.dispose);
  });
  ingredientRepositoryContract('Drift', () async {
    final db = ScandaglioDatabase(NativeDatabase.memory());
    final wsRepo = DriftWorkspaceRepository(db.workspaceDao);
    await wsRepo.save(_workspace());
    await wsRepo.save(_workspace(id: 'ws-2', name: 'Other'));
    return (
      repo: DriftIngredientRepository(db.ingredientDao),
      dispose: db.close,
    );
  });

  purchaseRepositoryContract('InMemory', () async {
    final repo = InMemoryPurchaseRepository();
    return (repo: repo, dispose: repo.dispose);
  });
  purchaseRepositoryContract('Drift', () async {
    final db = await _seededDb();
    return (repo: DriftPurchaseRepository(db.purchaseDao), dispose: db.close);
  });

  recipeRepositoryContract('InMemory', () async {
    final repo = InMemoryRecipeRepository();
    return (repo: repo, dispose: repo.dispose);
  });
  recipeRepositoryContract('Drift', () async {
    final db = await _seededDb();
    return (repo: DriftRecipeRepository(db.recipeDao), dispose: db.close);
  });
}
