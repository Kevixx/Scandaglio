import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_app/features/ai/providers.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_app/features/updates/providers.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Fake AI gateway returning scripted responses or errors in widget tests.
final class FakeRecipeAssistantGateway implements RecipeAssistantGateway {
  FakeRecipeAssistantGateway({this.response, this.error});

  AiDraftResponse? response;
  Exception? error;
  final List<AiDraftRequest> requests = [];
  int testCalls = 0;

  @override
  Future<AiDraftResponse> generateDraft(AiDraftRequest request) async {
    requests.add(request);
    if (error != null) throw error!;
    return response ?? const AiDraftResponse(assistantMessage: 'Draft ready.');
  }

  @override
  Future<void> testConnection() async {
    testCalls++;
    if (error != null) throw error!;
  }
}

/// In-memory release feed returning a fixed release or throwing on demand.
final class FakeReleaseFeedReader implements ReleaseFeedReader {
  FakeReleaseFeedReader({this.release, this.error});

  ReleaseInfo? release;
  Exception? error;
  int callCount = 0;

  @override
  Future<ReleaseInfo?> fetchLatestRelease() async {
    callCount++;
    if (error != null) throw error!;
    return release;
  }
}

/// Fake platform launcher recording update & release-page calls in tests.
final class FakeAppUpdateLauncher implements AppUpdateLauncher {
  FakeAppUpdateLauncher({
    this.platform = UpdatePlatformKind.linux,
    this.triggerOutcome = UpdateLaunchOutcome.launched,
    this.openResult = true,
  });

  @override
  final UpdatePlatformKind platform;

  final UpdateLaunchOutcome triggerOutcome;
  final bool openResult;
  final List<ReleaseInfo> triggeredReleases = [];
  final List<Uri> openedUrls = [];

  @override
  Future<UpdateLaunchOutcome> triggerUpdate(ReleaseInfo release) async {
    triggeredReleases.add(release);
    return triggerOutcome;
  }

  @override
  Future<bool> openReleasePage(Uri releaseUrl) async {
    openedUrls.add(releaseUrl);
    return openResult;
  }
}

/// Test harness wrapping [ScandaglioApp] with in-memory repositories,
/// preferences store, deterministic clock, and id generator.
final class TestAppHarness {
  TestAppHarness({
    AppPreferences initialPreferences = const AppPreferences(
      locale: Locale('en'),
    ),
    SemanticVersion? currentAppVersion,
    FakeReleaseFeedReader? releaseFeed,
    FakeAppUpdateLauncher? updateLauncher,
    AiEndpointConfig? initialAiConfig,
    FakeRecipeAssistantGateway? aiGateway,
  }) : clock = FakeClock(DateTime.utc(2026, 12, 22, 12)),
       ids = SequentialIdGenerator(prefix: 'test'),
       workspaces = InMemoryWorkspaceRepository(),
       ingredients = InMemoryIngredientRepository(),
       purchases = InMemoryPurchaseRepository(),
       recipes = InMemoryRecipeRepository(),
       preferencesStore = InMemoryPreferencesStore(initialPreferences),
       _initialPreferences = initialPreferences,
       currentAppVersion = currentAppVersion ?? SemanticVersion(0, 2, 2),
       releaseFeed = releaseFeed ?? FakeReleaseFeedReader(),
       updateLauncher = updateLauncher ?? FakeAppUpdateLauncher(),
       aiConfigStore = InMemoryAiEndpointConfigStore(initialAiConfig),
       initialAiConfig =
           initialAiConfig ??
           AiEndpointConfig.forPreset(AiProviderPreset.gemini),
       aiGateway = aiGateway ?? FakeRecipeAssistantGateway();

  final FakeClock clock;
  final SequentialIdGenerator ids;
  final InMemoryWorkspaceRepository workspaces;
  final InMemoryIngredientRepository ingredients;
  final InMemoryPurchaseRepository purchases;
  final InMemoryRecipeRepository recipes;
  final InMemoryPreferencesStore preferencesStore;
  final AppPreferences _initialPreferences;
  final SemanticVersion currentAppVersion;
  final FakeReleaseFeedReader releaseFeed;
  final FakeAppUpdateLauncher updateLauncher;
  final InMemoryAiEndpointConfigStore aiConfigStore;
  final AiEndpointConfig initialAiConfig;
  final FakeRecipeAssistantGateway aiGateway;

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
          currentAppVersionProvider.overrideWithValue(currentAppVersion),
          releaseFeedReaderProvider.overrideWithValue(releaseFeed),
          appUpdateLauncherProvider.overrideWithValue(updateLauncher),
          aiConfigStoreProvider.overrideWithValue(aiConfigStore),
          initialAiConfigProvider.overrideWithValue(initialAiConfig),
          recipeAssistantGatewayFactoryProvider.overrideWithValue(
            (_, _, _) => aiGateway,
          ),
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
