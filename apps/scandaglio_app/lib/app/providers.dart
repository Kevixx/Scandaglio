import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Root database provider — overridden in `main.dart` with the file-backed DB
/// and in widget tests with an in-memory DB or repository overrides.
final databaseProvider = Provider<ScandaglioDatabase>((ref) {
  throw UnimplementedError(
    'databaseProvider must be overridden at application startup.',
  );
});

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final idGeneratorProvider = Provider<IdGenerator>(
  (ref) => const UuidV7Generator(),
);

final workspaceRepositoryProvider = Provider<WorkspaceRepository>(
  (ref) => DriftWorkspaceRepository(ref.watch(databaseProvider).workspaceDao),
);

final ingredientRepositoryProvider = Provider<IngredientRepository>(
  (ref) => DriftIngredientRepository(ref.watch(databaseProvider).ingredientDao),
);

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => DriftPurchaseRepository(ref.watch(databaseProvider).purchaseDao),
);

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => DriftRecipeRepository(ref.watch(databaseProvider).recipeDao),
);

/// Default localized name supplied once during startup to seed the first
/// workspace if none exists yet.
final defaultWorkspaceNameProvider = Provider<String>((ref) => 'My Kitchen');

final ensureWorkspaceProvider = Provider<EnsureWorkspace>(
  (ref) => EnsureWorkspace(
    repository: ref.watch(workspaceRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final activeWorkspaceIdProvider = FutureProvider<String>((ref) async {
  final (syncedId, _) = ref.watch(
    cloudSyncProvider.select(
      (status) => (status.activeWorkspaceId, status.localResetEpoch),
    ),
  );
  if (syncedId != null) return syncedId;
  final workspace = await ref.watch(ensureWorkspaceProvider)(
    defaultName: ref.watch(defaultWorkspaceNameProvider),
  );
  return workspace.id;
});

final workspaceProvider = StreamProvider<Workspace>((ref) async* {
  final id = await ref.watch(activeWorkspaceIdProvider.future);
  await for (final ws in ref.watch(workspaceRepositoryProvider).watch(id)) {
    if (ws != null) yield ws;
  }
});

final ingredientsProvider = StreamProvider<List<Ingredient>>((ref) async* {
  final workspaceId = await ref.watch(activeWorkspaceIdProvider.future);
  yield* ref.watch(ingredientRepositoryProvider).watchAll(workspaceId);
});

final allIngredientsMapProvider = StreamProvider<Map<String, Ingredient>>((
  ref,
) async* {
  final workspaceId = await ref.watch(activeWorkspaceIdProvider.future);
  yield* ref
      .watch(ingredientRepositoryProvider)
      .watchAll(workspaceId, includeDeleted: true)
      .map((items) => {for (final item in items) item.id: item});
});

final purchasesProvider = StreamProvider<List<Purchase>>((ref) async* {
  final workspaceId = await ref.watch(activeWorkspaceIdProvider.future);
  yield* ref.watch(purchaseRepositoryProvider).watchAll(workspaceId);
});

final recipesProvider = StreamProvider<List<Recipe>>((ref) async* {
  final workspaceId = await ref.watch(activeWorkspaceIdProvider.future);
  yield* ref.watch(recipeRepositoryProvider).watchAll(workspaceId);
});

// Use cases
final saveIngredientProvider = Provider<SaveIngredient>(
  (ref) => SaveIngredient(
    repository: ref.watch(ingredientRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final deleteIngredientProvider = Provider<DeleteIngredient>(
  (ref) => DeleteIngredient(
    repository: ref.watch(ingredientRepositoryProvider),
    recipes: ref.watch(recipeRepositoryProvider),
    purchases: ref.watch(purchaseRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final savePurchaseProvider = Provider<SavePurchase>(
  (ref) => SavePurchase(
    repository: ref.watch(purchaseRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final savePurchaseWithIngredientsProvider =
    Provider<SavePurchaseWithIngredients>(
      (ref) => SavePurchaseWithIngredients(
        saveIngredient: ref.watch(saveIngredientProvider),
        savePurchase: ref.watch(savePurchaseProvider),
      ),
    );

final deletePurchaseProvider = Provider<DeletePurchase>(
  (ref) => DeletePurchase(
    repository: ref.watch(purchaseRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final saveRecipeProvider = Provider<SaveRecipe>(
  (ref) => SaveRecipe(
    repository: ref.watch(recipeRepositoryProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
  ),
);

final saveRecipeWithIngredientsProvider = Provider<SaveRecipeWithIngredients>(
  (ref) => SaveRecipeWithIngredients(
    saveIngredient: ref.watch(saveIngredientProvider),
    saveRecipe: ref.watch(saveRecipeProvider),
  ),
);

final updateRecipeLineAndIngredientProvider =
    Provider<UpdateRecipeLineAndIngredient>(
      (ref) => UpdateRecipeLineAndIngredient(
        saveIngredient: ref.watch(saveIngredientProvider),
        savePurchase: ref.watch(savePurchaseProvider),
        saveRecipe: ref.watch(saveRecipeProvider),
      ),
    );

final deleteRecipeProvider = Provider<DeleteRecipe>(
  (ref) => DeleteRecipe(
    repository: ref.watch(recipeRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final saveWorkspaceSettingsProvider = Provider<SaveWorkspaceSettings>(
  (ref) => SaveWorkspaceSettings(
    repository: ref.watch(workspaceRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

// Pure domain calculators & derived models
final purchaseHistoryProvider = Provider<PurchaseHistory>((ref) {
  final purchases = ref.watch(purchasesProvider).asData?.value ?? const [];
  final ingredients =
      ref.watch(allIngredientsMapProvider).asData?.value ?? const {};
  return PurchaseHistory(purchases, ingredientsById: ingredients);
});

final ingredientFilterProvider = Provider<IngredientFilter>(
  (ref) => const IngredientFilter(),
);

final suppliersByIngredientProvider = Provider<Map<String, Set<String>>>((ref) {
  final purchases = ref.watch(purchasesProvider).asData?.value ?? const [];
  return ref.watch(ingredientFilterProvider).suppliersByIngredient(purchases);
});

final apUnitCostsProvider = Provider<Map<String, Money>>((ref) {
  final workspace = ref.watch(workspaceProvider).asData?.value;
  if (workspace == null) return const {};
  final history = ref.watch(purchaseHistoryProvider);
  final ingredients =
      ref.watch(allIngredientsMapProvider).asData?.value ?? const {};
  final strategy = CostingStrategy.forMethod(workspace.costingMethod);
  return const UnitCostResolver().resolve(
    history,
    strategy,
    ingredientsById: ingredients,
  );
});

final availableEpStockProvider = Provider<Map<String, Quantity>>((ref) {
  final history = ref.watch(purchaseHistoryProvider);
  final ingredients =
      ref.watch(allIngredientsMapProvider).asData?.value ?? const {};
  return const StockCalculator().availableEp(
    history: history,
    ingredientsById: ingredients,
  );
});

final recipeCostCalculatorProvider = Provider<RecipeCostCalculator>(
  (ref) => const RecipeCostCalculator(),
);

final priceSuggesterProvider = Provider<PriceSuggester>(
  (ref) => const PriceSuggester(),
);

final priceAnalyzerProvider = Provider<PriceAnalyzer>(
  (ref) => const PriceAnalyzer(),
);

final recipeScalerProvider = Provider<RecipeScaler>(
  (ref) => const RecipeScaler(),
);

final portionPlannerProvider = Provider<PortionPlanner>(
  (ref) => const PortionPlanner(),
);

final leftoverCalculatorProvider = Provider<LeftoverCalculator>(
  (ref) => const LeftoverCalculator(),
);
