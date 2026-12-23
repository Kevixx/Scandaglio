import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

import '../helpers/builders.dart';

void main() {
  group('Ingredient cross-dimension unit conversion (US-104)', () {
    test('converts mass <-> volume using density g/ml', () {
      final oliveOilVol = anIngredient()
          .withId('oil-vol')
          .withName('Olive oil')
          .withDimension(Dimension.volume)
          .withDensityGPerMl('0.91')
          .build();

      expect(oliveOilVol.acceptsUnit(Unit.litre), isTrue);
      expect(oliveOilVol.acceptsUnit(Unit.gram), isTrue);
      expect(oliveOilVol.acceptsUnit(Unit.kilogram), isTrue);
      expect(oliveOilVol.acceptsUnit(Unit.piece), isFalse);
      expect(
        oliveOilVol.allowedUnits,
        containsAll([Unit.gram, Unit.kilogram, Unit.millilitre, Unit.litre]),
      );
      expect(oliveOilVol.allowedUnits, isNot(contains(Unit.piece)));

      // 91 g of olive oil (density 0.91 g/ml) = 100 ml.
      expect(
        oliveOilVol.toBaseQuantity(Quantity.parse('91', Unit.gram)),
        Quantity.parse('100', Unit.millilitre),
      );
      // Same-dimension conversion still works.
      expect(
        oliveOilVol.toBaseQuantity(Quantity.parse('1', Unit.litre)),
        Quantity.parse('1000', Unit.millilitre),
      );

      final oliveOilMass = anIngredient()
          .withId('oil-mass')
          .withName('Olive oil')
          .withDimension(Dimension.mass)
          .withDensityGPerMl('0.91')
          .build();

      // 1 l (1000 ml) of olive oil = 910 g.
      expect(
        oliveOilMass.toBaseQuantity(Quantity.parse('1', Unit.litre)),
        Quantity.parse('910', Unit.gram),
      );
    });

    test('converts count <-> mass using average grams per piece', () {
      final eggsByCount = anIngredient()
          .withId('eggs-pc')
          .withName('Eggs')
          .withDimension(Dimension.count)
          .withGramsPerPiece('60')
          .build();

      expect(eggsByCount.acceptsUnit(Unit.piece), isTrue);
      expect(eggsByCount.acceptsUnit(Unit.gram), isTrue);
      expect(eggsByCount.acceptsUnit(Unit.litre), isFalse);
      // 120 g of eggs @ 60 g/pc = 2 pc.
      expect(
        eggsByCount.toBaseQuantity(Quantity.parse('120', Unit.gram)),
        Quantity.parse('2', Unit.piece),
      );

      final eggsByMass = anIngredient()
          .withId('eggs-g')
          .withName('Eggs')
          .withDimension(Dimension.mass)
          .withGramsPerPiece('60')
          .build();

      // 1 dozen (12 pc) @ 60 g/pc = 720 g.
      expect(
        eggsByMass.toBaseQuantity(Quantity.parse('1', Unit.dozen)),
        Quantity.parse('720', Unit.gram),
      );
    });

    test(
      'converts count <-> volume transitively when both factors are set',
      () {
        final eggLiquid = anIngredient()
            .withId('egg-liq')
            .withName('Whole egg')
            .withDimension(Dimension.volume)
            .withDensityGPerMl('1.0')
            .withGramsPerPiece('60')
            .build();

        expect(eggLiquid.allowedUnits, Unit.values);
        // 2 pc -> 120 g -> 120 ml.
        expect(
          eggLiquid.toBaseQuantity(Quantity.parse('2', Unit.piece)),
          Quantity.parse('120', Unit.millilitre),
        );

        final eggCount = anIngredient()
            .withId('egg-cnt')
            .withName('Whole egg')
            .withDimension(Dimension.count)
            .withDensityGPerMl('1.0')
            .withGramsPerPiece('60')
            .build();

        // 180 ml -> 180 g -> 3 pc.
        expect(
          eggCount.toBaseQuantity(Quantity.parse('180', Unit.millilitre)),
          Quantity.parse('3', Unit.piece),
        );
      },
    );

    test('throws ArgumentError when required conversion factor is missing', () {
      final plainSalt = anIngredient()
          .withId('salt')
          .withName('Salt')
          .withDimension(Dimension.mass)
          .build();

      expect(plainSalt.acceptsUnit(Unit.litre), isFalse);
      expect(plainSalt.acceptsUnit(Unit.piece), isFalse);
      expect(
        () => plainSalt.toBaseQuantity(Quantity.parse('1', Unit.litre)),
        throwsArgumentError,
      );
      expect(
        () => plainSalt.toBaseQuantity(Quantity.parse('1', Unit.piece)),
        throwsArgumentError,
      );
    });
  });

  group('IngredientFilter & IngredientQuery (US-105)', () {
    const filter = IngredientFilter();

    final spaghetti = anIngredient()
        .withId('ing-pasta')
        .withName('Spaghetti')
        .withCategory('Pasta')
        .build();
    final guanciale = anIngredient()
        .withId('ing-meat')
        .withName('Guanciale')
        .withCategory('Cured meat')
        .build();
    final oliveOil = anIngredient()
        .withId('ing-oil')
        .withName('Extra Virgin Olive Oil')
        .withCategory('pantry')
        .build();
    final uncategorized = anIngredient()
        .withId('ing-salt')
        .withName('Sea Salt')
        .withCategory('')
        .build();
    final deletedIng = anIngredient()
        .withId('ing-del')
        .withName('Old Butter')
        .withCategory('Dairy')
        .deleted()
        .build();

    final purchases = [
      aPurchase().withId('p-1').withSupplier('Mercato Centrale').withLines([
        PurchaseLine(
          id: 'pl-1',
          ingredientId: spaghetti.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('2.40', kTestCurrency),
        ),
        PurchaseLine(
          id: 'pl-2',
          ingredientId: guanciale.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('18.00', kTestCurrency),
        ),
      ]).build(),
      aPurchase().withId('p-2').withSupplier('Frantoio Rossi').withLines([
        PurchaseLine(
          id: 'pl-3',
          ingredientId: oliveOil.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.litre),
          totalPrice: Money.parse('9.10', kTestCurrency),
        ),
      ]).build(),
      aPurchase().withId('p-blank').withSupplier('   ').withLines([
        PurchaseLine(
          id: 'pl-4',
          ingredientId: uncategorized.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('1.00', kTestCurrency),
        ),
      ]).build(),
      aPurchase()
          .withId('p-del')
          .withSupplier('Deleted Supplier')
          .deleted()
          .withLines([
            PurchaseLine(
              id: 'pl-5',
              ingredientId: spaghetti.id,
              packCount: Decimal.one,
              packSize: Quantity.parse('1', Unit.kilogram),
              totalPrice: Money.parse('2.00', kTestCurrency),
            ),
          ])
          .build(),
    ];

    test(
      'extracts distinct categories and suppliers ignoring deleted/blank',
      () {
        expect(
          filter.distinctCategories([
            spaghetti,
            guanciale,
            oliveOil,
            uncategorized,
            deletedIng,
          ]),
          ['Cured meat', 'pantry', 'Pasta'],
        );
        expect(
          filter.distinctSuppliers(purchases),
          ['Frantoio Rossi', 'Mercato Centrale'],
        );
        final map = filter.suppliersByIngredient(purchases);
        expect(map[spaghetti.id], {'Mercato Centrale'});
        expect(map[oliveOil.id], {'Frantoio Rossi'});
        expect(map[uncategorized.id], isNull);
      },
    );

    test(
      'filters by search text (name, category, supplier), category & supplier',
      () {
        final all = [spaghetti, guanciale, oliveOil, uncategorized];
        final suppliers = filter.suppliersByIngredient(purchases);

        // Empty query returns everything.
        expect(
          filter.apply(
            ingredients: all,
            query: IngredientQuery.empty,
            suppliersByIngredient: suppliers,
          ),
          all,
        );
        expect(IngredientQuery.empty.isEmpty, isTrue);

        // Search by name (case-insensitive).
        expect(
          filter.apply(
            ingredients: all,
            query: const IngredientQuery(searchText: '  oil '),
            suppliersByIngredient: suppliers,
          ),
          [oliveOil],
        );

        // Search by category substring.
        expect(
          filter.apply(
            ingredients: all,
            query: const IngredientQuery(searchText: 'cured'),
            suppliersByIngredient: suppliers,
          ),
          [guanciale],
        );

        // Search by supplier substring.
        expect(
          filter.apply(
            ingredients: all,
            query: const IngredientQuery(searchText: 'rossi'),
            suppliersByIngredient: suppliers,
          ),
          [oliveOil],
        );

        // Category facet filter.
        expect(
          filter.apply(
            ingredients: all,
            query: const IngredientQuery(category: 'pasta'),
            suppliersByIngredient: suppliers,
          ),
          [spaghetti],
        );

        // Supplier facet filter combined with search text.
        final query = IngredientQuery.empty.copyWith(
          supplier: 'Mercato Centrale',
          searchText: 'guan',
        );
        expect(query.isEmpty, isFalse);
        expect(
          filter.apply(
            ingredients: all,
            query: query,
            suppliersByIngredient: suppliers,
          ),
          [guanciale],
        );

        // copyWith preserving & clearing facets + value equality.
        final withCat = query.copyWith(category: 'Cured meat');
        expect(withCat.category, 'Cured meat');
        expect(withCat.supplier, 'Mercato Centrale');
        final unchanged = withCat.copyWith(searchText: 'guanciale');
        expect(unchanged.category, 'Cured meat');
        expect(unchanged.supplier, 'Mercato Centrale');
        final cleared = withCat.copyWith(
          searchText: '',
          clearCategory: true,
          clearSupplier: true,
        );
        expect(cleared, IngredientQuery.empty);
        expect(cleared.hashCode, IngredientQuery.empty.hashCode);
      },
    );
  });
}
