import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/scandaglio_app.dart';
import 'package:scandaglio_app/features/ai/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_app/features/updates/desktop_update_installer.dart';
import 'package:scandaglio_app/features/updates/providers.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_core/testing.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Minimal offline/signed-out sync gateway fake so widget tests with a
/// configured [SyncConfig] never open real `HttpClient` sockets.
final class FakeSignedOutSyncGateway
    implements CloudAuthGateway, RemoteSyncGateway {
  @override
  CloudUser? get currentUser => null;

  @override
  String? get currentAccessToken => null;

  @override
  Stream<CloudUser?> get authStateChanges => const Stream.empty();

  @override
  Future<void> restoreSession() async {}

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async => const AuthFailure(AuthFailureCode.invalidCredentials);

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
  }) async => const AuthFailure(AuthFailureCode.invalidCredentials);

  @override
  Future<AuthFailureCode?> resetPasswordForEmail({
    required String email,
  }) async => AuthFailureCode.notConfigured;

  @override
  Future<AuthFailureCode?> updatePassword({
    required String newPassword,
  }) async => AuthFailureCode.notConfigured;

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthFailureCode?> deleteAccount() async =>
      AuthFailureCode.notConfigured;

  @override
  Future<List<Map<String, Object?>>> listWorkspaces() async => const [];

  @override
  Future<void> push(SyncPayload payload) async {}

  @override
  Future<SyncPayload> pull({
    required String workspaceId,
    DateTime? sinceServerUpdatedAt,
  }) async => SyncPayload.empty;

  @override
  Stream<void> watchWorkspaceChanges(String workspaceId) =>
      const Stream.empty();

  @override
  Future<void> dispose() async {}
}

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
    this.onTrigger,
  });

  @override
  final UpdatePlatformKind platform;

  final UpdateLaunchOutcome triggerOutcome;
  final bool openResult;
  final Future<UpdateLaunchOutcome> Function(
    ReleaseInfo release,
    UpdateProgressCallback? onProgress,
  )?
  onTrigger;
  final List<ReleaseInfo> triggeredReleases = [];
  final List<Uri> openedUrls = [];
  int exitForRestartCalls = 0;

  @override
  Future<UpdateLaunchOutcome> triggerUpdate(
    ReleaseInfo release, {
    UpdateProgressCallback? onProgress,
  }) async {
    triggeredReleases.add(release);
    if (onTrigger != null) {
      return onTrigger!(release, onProgress);
    }
    return triggerOutcome;
  }

  @override
  Future<bool> openReleasePage(Uri releaseUrl) async {
    openedUrls.add(releaseUrl);
    return openResult;
  }

  @override
  Future<void> exitForRestart() async {
    exitForRestartCalls++;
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
    SyncConfig? initialSyncConfig,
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
       initialSyncConfig = initialSyncConfig ?? SyncConfig.empty,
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
  final SyncConfig initialSyncConfig;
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
          initialSyncConfigProvider.overrideWithValue(initialSyncConfig),
          syncClientFactoryProvider.overrideWithValue((_, _) {
            final fake = FakeSignedOutSyncGateway();
            return (auth: fake, remote: fake);
          }),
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
