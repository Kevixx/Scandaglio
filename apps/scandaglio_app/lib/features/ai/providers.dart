import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Factory creating a [RecipeAssistantGateway] for an [AiEndpointConfig].
/// Overridden in widget tests with an in-memory fake.
typedef RecipeAssistantGatewayFactory =
    RecipeAssistantGateway Function(
      AiEndpointConfig config,
      SyncConfig syncConfig,
      String? Function() accessTokenProvider,
    );

RecipeAssistantGateway _defaultGatewayFactory(
  AiEndpointConfig config,
  SyncConfig syncConfig,
  String? Function() accessTokenProvider,
) => OpenAiCompatibleRecipeGateway(
  config: config,
  syncConfig: syncConfig,
  accessTokenProvider: accessTokenProvider,
);

/// Device-local persistence port for [AiEndpointConfig].
final aiConfigStoreProvider = Provider<AiEndpointConfigStore>(
  (ref) => InMemoryAiEndpointConfigStore(),
);

/// Initial [AiEndpointConfig] loaded at startup (overridden in `main.dart`).
final initialAiConfigProvider = Provider<AiEndpointConfig>(
  (ref) => AiEndpointConfig.fromEnvironment(),
);

/// Gateway factory provider (overridden in tests).
final recipeAssistantGatewayFactoryProvider =
    Provider<RecipeAssistantGatewayFactory>((ref) => _defaultGatewayFactory);

final aiEndpointConfigProvider =
    NotifierProvider<AiEndpointConfigNotifier, AiEndpointConfig>(
      AiEndpointConfigNotifier.new,
    );

/// Manages persisted AI endpoint configuration and connection testing (US-308).
final class AiEndpointConfigNotifier extends Notifier<AiEndpointConfig> {
  @override
  AiEndpointConfig build() => ref.watch(initialAiConfigProvider);

  /// Persists and activates [config] on this device.
  Future<void> save(AiEndpointConfig config) async {
    state = config;
    await ref.read(aiConfigStoreProvider).save(config);
  }

  /// Tests connectivity and credentials against [candidate] (or active state).
  Future<void> testConnection([AiEndpointConfig? candidate]) async {
    final config = candidate ?? state;
    final syncController = ref.read(cloudSyncProvider.notifier);
    final gateway = ref.read(recipeAssistantGatewayFactoryProvider)(
      config,
      syncController.activeConfig,
      () => syncController.activeAccessToken,
    );
    await gateway.testConnection();
  }
}

/// Conversation state for the AI recipe assistant dialog.
@immutable
final class AiRecipeChatState {
  const AiRecipeChatState({
    this.messages = const [],
    this.isSending = false,
    this.errorCode,
  });

  final List<AiChatMessage> messages;
  final bool isSending;
  final AiErrorCode? errorCode;

  AiRecipeChatState copyWith({
    List<AiChatMessage>? messages,
    bool? isSending,
    AiErrorCode? errorCode,
    bool clearError = false,
  }) => AiRecipeChatState(
    messages: messages ?? this.messages,
    isSending: isSending ?? this.isSending,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );
}

final aiRecipeChatProvider =
    NotifierProvider<AiRecipeChatNotifier, AiRecipeChatState>(
      AiRecipeChatNotifier.new,
    );

/// Drives iterative recipe drafting & refinement against the active AI model.
final class AiRecipeChatNotifier extends Notifier<AiRecipeChatState> {
  @override
  AiRecipeChatState build() => const AiRecipeChatState();

  /// Sends [prompt] in the active conversation and appends the model's reply.
  Future<void> sendPrompt(String prompt, {required String localeCode}) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final updatedMessages = [
      ...state.messages,
      AiChatMessage(role: AiChatRole.user, text: trimmed),
    ];
    state = state.copyWith(
      messages: updatedMessages,
      isSending: true,
      clearError: true,
    );

    try {
      final workspace = await ref.read(workspaceProvider.future);
      final ingredients = await ref.read(ingredientsProvider.future);
      final config = ref.read(aiEndpointConfigProvider);
      final syncController = ref.read(cloudSyncProvider.notifier);
      final gateway = ref.read(recipeAssistantGatewayFactoryProvider)(
        config,
        syncController.activeConfig,
        () => syncController.activeAccessToken,
      );

      final response = await gateway.generateDraft(
        AiDraftRequest(
          messages: updatedMessages,
          currency: workspace.currency,
          localeCode: localeCode,
          existingIngredientNames: [for (final ing in ingredients) ing.name],
        ),
      );
      if (!ref.mounted) return;

      state = state.copyWith(
        messages: [
          ...updatedMessages,
          AiChatMessage(
            role: AiChatRole.assistant,
            text: response.assistantMessage,
            draft: response.draft,
          ),
        ],
        isSending: false,
        clearError: true,
      );
    } on AiGatewayException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(isSending: false, errorCode: error.code);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSending: false,
        errorCode: AiErrorCode.serverError,
      );
    }
  }

  /// Clears conversation turns and errors to start a fresh dish draft.
  void clear() {
    state = const AiRecipeChatState();
  }
}
