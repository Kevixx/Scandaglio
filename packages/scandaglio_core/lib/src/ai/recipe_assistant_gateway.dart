import 'package:scandaglio_core/src/ai/ai_draft_request.dart';
import 'package:scandaglio_core/src/ai/ai_draft_response.dart';

/// Focused port for calling an AI model to draft or refine restaurant recipes
/// (US-308). Implemented in `scandaglio_data` for OpenAI-compatible providers
/// and Supabase Edge Functions.
abstract interface class RecipeAssistantGateway {
  /// Generates or updates a recipe draft from the conversation in [request].
  Future<AiDraftResponse> generateDraft(AiDraftRequest request);

  /// Performs a lightweight connectivity / credential check against the
  /// configured endpoint.
  Future<void> testConnection();
}
