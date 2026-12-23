import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_core/testing.dart';

/// Test harness wrapping [ScandaglioApp] with in-memory repositories,
/// preferences store, deterministic clock, and id generator.
final class TestAppHarness {
  TestAppHarness({
    AppPreferences initialPreferences = const AppPreferences(
      locale: Locale('en'),
    ),
  }) : clock = FakeClock(DateTime.utc(2026, 12, 22, 12)),
       ids = SequentialIdGenerator(prefix: 'test'),
       workspaces = InMemoryWorkspaceRepository(),
       ingredients = InMemoryIngredientRepository(),
       purchases = InMemoryPurchaseRepository(),
       recipes = InMemoryRecipeRepository(),
       preferencesStore = InMemoryPreferencesStore(initialPreferences),
       _initialPreferences = initialPreferences;

  final FakeClock clock;
  final SequentialIdGenerator ids;
  final InMemoryWorkspaceRepository workspaces;
  final InMemoryIngredientRepository ingredients;
  final InMemoryPurchaseRepository purchases;
  final InMemoryRecipeRepository recipes;
  final InMemoryPreferencesStore preferencesStore;
  final AppPreferences _initialPreferences;

  Future<void> pump(
    WidgetTester tester, {
    Size surfaceSize = const Size(1280, 900),
    String initialLocation = '/recipes',
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock),
          idGeneratorProvider.overrideWithValue(ids),
          workspaceRepositoryProvider.overrideWithValue(workspaces),
          ingredientRepositoryProvider.overrideWithValue(ingredients),
          purchaseRepositoryProvider.overrideWithValue(purchases),
          recipeRepositoryProvider.overrideWithValue(recipes),
          preferencesStoreProvider.overrideWithValue(preferencesStore),
          initialPreferencesProvider.overrideWithValue(_initialPreferences),
        ],
        child: ScandaglioApp(initialLocation: initialLocation),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> dispose() async {
    await workspaces.dispose();
    await ingredients.dispose();
    await purchases.dispose();
    await recipes.dispose();
  }
}
