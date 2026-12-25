import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/ai/ai_recipe_draft.dart';

/// Parsed outcome returned by a recipe assistant gateway.
@immutable
final class AiDraftResponse {
  /// Creates an [AiDraftResponse].
  const AiDraftResponse({
    required this.assistantMessage,
    this.draft,
  });

  /// Short chef-facing message explaining the drafted or revised recipe.
  final String assistantMessage;

  /// Structured recipe draft ready to pre-fill the Recipe Editor, if present.
  final AiRecipeDraft? draft;

  @override
  bool operator ==(Object other) =>
      other is AiDraftResponse &&
      other.assistantMessage == assistantMessage &&
      other.draft == draft;

  @override
  int get hashCode => Object.hash(assistantMessage, draft);
}
