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
    Money? defaultUnitCost,
    Decimal? densityGPerMl,
    Decimal? gramsPerPiece,
    DateTime? deletedAt,
  }) : _id = id,
       _workspaceId = workspaceId,
       _name = name,
       _category = category,
       _dimension = dimension,
       _yieldRate = yieldRate ?? Percentage.hundred,
       _defaultUnitCost = defaultUnitCost,
       _densityGPerMl = densityGPerMl,
       _gramsPerPiece = gramsPerPiece,
       _deletedAt = deletedAt;

  final String _id;
  final String _workspaceId;
  final String _name;
  final String _category;
  final Dimension _dimension;
  final Percentage _yieldRate;
  final Money? _defaultUnitCost;
  final Decimal? _densityGPerMl;
  final Decimal? _gramsPerPiece;
  final DateTime? _deletedAt;

  IngredientBuilder withId(String value) => IngredientBuilder._(
    id: value,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withName(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: value,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withCategory(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: value,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withDimension(Dimension value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: value,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withYieldPercent(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: Percentage.parsePercent(value),
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withDefaultUnitCost(Money? value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: value,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withDensityGPerMl(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: Decimal.parse(value),
    gramsPerPiece: _gramsPerPiece,
    deletedAt: _deletedAt,
  );

  IngredientBuilder withGramsPerPiece(String value) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: Decimal.parse(value),
    deletedAt: _deletedAt,
  );

  IngredientBuilder deleted([DateTime? at]) => IngredientBuilder._(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
    deletedAt: at ?? kTestNow,
  );

  Ingredient build() => Ingredient(
    id: _id,
    workspaceId: _workspaceId,
    name: _name,
    category: _category,
    dimension: _dimension,
    yieldRate: _yieldRate,
    defaultUnitCost: _defaultUnitCost,
    densityGPerMl: _densityGPerMl,
    gramsPerPiece: _gramsPerPiece,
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
    String supplier = 'Metro',
    List<PurchaseLine>? lines,
    DateTime? deletedAt,
  }) : _id = id,
       _purchasedAt = purchasedAt ?? kTestNow,
       _supplier = supplier,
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
  final String _supplier;
  final List<PurchaseLine> _lines;
  final DateTime? _deletedAt;

  PurchaseBuilder withId(String value) => PurchaseBuilder._(
    id: value,
    purchasedAt: _purchasedAt,
    supplier: _supplier,
    lines: _lines,
    deletedAt: _deletedAt,
  );

  PurchaseBuilder withSupplier(String value) => PurchaseBuilder._(
    id: _id,
    purchasedAt: _purchasedAt,
    supplier: value,
    lines: _lines,
    deletedAt: _deletedAt,
  );

  PurchaseBuilder withLines(List<PurchaseLine> value) => PurchaseBuilder._(
    id: _id,
    purchasedAt: _purchasedAt,
    supplier: _supplier,
    lines: value,
    deletedAt: _deletedAt,
  );

  PurchaseBuilder deleted([DateTime? at]) => PurchaseBuilder._(
    id: _id,
    purchasedAt: _purchasedAt,
    supplier: _supplier,
    lines: _lines,
    deletedAt: at ?? kTestNow,
  );

  Purchase build() => Purchase(
    id: _id,
    workspaceId: kTestWorkspaceId,
    purchasedAt: _purchasedAt,
    currency: kTestCurrency,
    supplier: _supplier,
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
    Percentage? targetFoodCost,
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
       _targetFoodCost = targetFoodCost,
       _menuPrice = menuPrice;

  final String _id;
  final String _name;
  final Decimal _portions;
  final List<RecipeLine> _lines;
  final Percentage? _qFactor;
  final Percentage? _targetFoodCost;
  final Money? _menuPrice;

  RecipeBuilder withName(String value) => RecipeBuilder._(
    id: _id,
    name: value,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    targetFoodCost: _targetFoodCost,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withPortions(String value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: Decimal.parse(value),
    lines: _lines,
    qFactor: _qFactor,
    targetFoodCost: _targetFoodCost,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withLines(List<RecipeLine> value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: value,
    qFactor: _qFactor,
    targetFoodCost: _targetFoodCost,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withQFactor(Percentage? value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: value,
    targetFoodCost: _targetFoodCost,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withTargetFoodCost(Percentage? value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    targetFoodCost: value,
    menuPrice: _menuPrice,
  );

  RecipeBuilder withMenuPrice(Money? value) => RecipeBuilder._(
    id: _id,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    targetFoodCost: _targetFoodCost,
    menuPrice: value,
  );

  Recipe build() => Recipe(
    id: _id,
    workspaceId: kTestWorkspaceId,
    name: _name,
    portions: _portions,
    lines: _lines,
    qFactor: _qFactor,
    targetFoodCost: _targetFoodCost,
    menuPrice: _menuPrice,
    createdAt: kTestNow,
    updatedAt: kTestNow,
  );
}
