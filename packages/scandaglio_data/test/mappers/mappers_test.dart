import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

void main() {
  final iso = DateTime.utc(2026, 12, 22, 12).toIso8601String();

  group('Mappers fail clearly on corrupted stored codes', () {
    test('WorkspaceMapper throws FormatException on unknown costingMethod', () {
      final row = WorkspacesTableData(
        id: 'ws-1',
        name: 'Kitchen',
        currency: 'EUR',
        vatRate: '0.1',
        targetFoodCost: '0.3',
        defaultQFactor: '0.03',
        costingMethod: 'bogus',
        createdAt: iso,
        updatedAt: iso,
      );
      expect(
        () => const WorkspaceMapper().toDomain(row),
        throwsFormatException,
      );
    });

    test('IngredientMapper throws FormatException on unknown dimension', () {
      final row = IngredientsTableData(
        id: 'i-1',
        workspaceId: 'ws-1',
        name: 'Salt',
        category: '',
        dimension: 'length',
        yieldFraction: '1',
        createdAt: iso,
        updatedAt: iso,
      );
      expect(
        () => const IngredientMapper().toDomain(row),
        throwsFormatException,
      );
    });

    test('PurchaseMapper throws FormatException on unknown unit code', () {
      final header = PurchasesTableData(
        id: 'p-1',
        workspaceId: 'ws-1',
        purchasedAt: iso,
        currency: 'EUR',
        supplier: '',
        note: '',
        createdAt: iso,
        updatedAt: iso,
      );
      final line = PurchaseLinesTableData(
        id: 'pl-1',
        workspaceId: 'ws-1',
        purchaseId: 'p-1',
        ingredientId: 'i-1',
        position: 0,
        packCount: '1',
        packSizeAmount: '1',
        packSizeUnit: 'furlong',
        totalPriceAmount: '1.00',
        currency: 'EUR',
        createdAt: iso,
        updatedAt: iso,
      );
      expect(
        () => const PurchaseMapper().toDomain(header, [line]),
        throwsFormatException,
      );
    });

    test('RecipeMapper throws FormatException on unknown unit code', () {
      final header = RecipesTableData(
        id: 'r-1',
        workspaceId: 'ws-1',
        name: 'Soup',
        portions: '1',
        notes: '',
        createdAt: iso,
        updatedAt: iso,
      );
      final line = RecipeLinesTableData(
        id: 'rl-1',
        workspaceId: 'ws-1',
        recipeId: 'r-1',
        ingredientId: 'i-1',
        position: 0,
        quantityAmount: '100',
        quantityUnit: 'bucket',
        createdAt: iso,
        updatedAt: iso,
      );
      expect(
        () => const RecipeMapper().toDomain(header, [line]),
        throwsFormatException,
      );
    });
  });
}
