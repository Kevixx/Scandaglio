import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

final DateTime kTestNow = DateTime.utc(2026, 12, 22, 12);
const String kTestWorkspaceId = 'ws-1';
const String kTestCurrency = 'EUR';

IngredientBuilder anIngredient() => IngredientBuilder._();

final class IngredientBuilder {
  IngredientBuilder._({
    String id = 'ing-1',
    String workspaceId = kTestWorkspaceId,
    String name = 'Spaghetti',
    String category = 'Pasta',
    Dimension dimension = Dimension.mass,
    Percentage? yieldRate,
    DateTime? deletedAt,
  }) : _id = id,
       _workspaceId = workspaceId,
       _name = name,
       _category = category,
       _dimension = dimension,
       _yieldRate = yieldRate ?? Percentage.hundred,
       _deletedAt = deletedAt;

  final String _id;
  final String _workspaceId;
  final String _name;
  final String _category;
  final Dimension _dimension;
  final Percentage _yieldRate;
  final DateTime? _deletedAt;

  IngredientBuilder withId(String value) => IngredientBuilder._(
    id: value,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withName(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: value,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withDimension(Dimension value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: value,
    yieldRate: _yieldRate,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withYieldPercent(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: Percentage.parsePercent(value),
    deletedAt: _deletedAt,
  );

  Ingredient build() => Ingredient(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    createdAt: kTestNow,
    updatedAt: kTestNow,
    deletedAt: _deletedAt,
  );
}

PurchaseBuilder aPurchase() => PurchaseBuilder._();

final class PurchaseBuilder {
  PurchaseBuilder._({
    String id = 'pur-1',
    DateTime? purchasedAt,
    List<PurchaseLine>? lines,
    DateTime? deletedAt,
  }) : _id = id,
       _purchasedAt = purchasedAt ?? kTestNow,
       _lines =
           lines ??
           [
             PurchaseLine(
               id: 'pl-1',
               ingredientId: 'ing-1',
               packCount: Decimal.one,
               packSize: Quantity.parse('1', Unit.kilogram),
               totalPrice: Money.parse('2.40', kTestCurrency),
             ),
           ],
       _deletedAt = deletedAt;

  final String _id;
  final DateTime _purchasedAt;
  final List<PurchaseLine> _lines;
  final DateTime? _deletedAt;

  PurchaseBuilder withId(String value) => PurchaseBuilder._(
    id: value,
    purchasedAt: _purchasedAt,
    lines: _lines,
    deletedAt: _deletedAt,
  );

  PurchaseBuilder withLines(List<PurchaseLine> value) => PurchaseBuilder._(
    id: _id,
    purchasedAt: _purchasedAt,
    lines: value,
    deletedAt: _deletedAt,
  );

  PurchaseBuilder deleted([DateTime? at]) => PurchaseBuilder._(
    id: _id,
    purchasedAt: _purchasedAt,
    lines: _lines,
    deletedAt: at ?? kTestNow,
  );

  Purchase build() => Purchase(
    id: _id,
    workspaceId: kTestWorkspaceId,
    purchasedAt: _purchasedAt,
    currency: kTestCurrency,
    supplier: 'Metro',
    lines: _lines,
    createdAt: kTestNow,
    updatedAt: kTestNow,
    deletedAt: _deletedAt,
  );
}

RecipeBuilder aRecipe() => RecipeBuilder._();

final class RecipeBuilder {
  RecipeBuilder._({
    String id = 'rec-1',
    String name = 'Spaghetti alla carbonara',
    Decimal? portions,
    List<RecipeLine>? lines,
    Percentage? qFactor,
    Money? menuPrice,
  }) : _id = id,
       _name = name,
       _portions = portions ?? Decimal.one,
       _lines =
           lines ??
           [
             RecipeLine(
               id: 'rl-1',
               ingredientId: 'ing-1',
               quantity: Quantity.parse('100', Unit.gram),
             ),
           ],
       _qFactor = qFactor,
       _menuPrice = menuPrice;

  final String _id;
  final String _name;
  final Decimal _portions;
  final List<RecipeLine> _lines;
  final Percentage? _qFactor;
  final Money? _menuPrice;

  RecipeBuilder withName(String value) => RecipeBuilder._(
    id: _id,
    name: value,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withPortions(String value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: Decimal.parse(value),
    lines: _lines,
    qFactor: _qFactor,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withLines(List<RecipeLine> value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: value,
    qFactor: _qFactor,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withQFactor(Percentage? value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: value,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withMenuPrice(Money? value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    menuPrice: value,
  );

  Recipe build() => Recipe(
    id: _id,
    workspaceId: kTestWorkspaceId,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    menuPrice: _menuPrice,
    createdAt: kTestNow,
    updatedAt: kTestNow,
  );
}
