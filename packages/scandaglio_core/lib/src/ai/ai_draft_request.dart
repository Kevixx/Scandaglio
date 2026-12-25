import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/ai/ai_chat_message.dart';
import 'package:scandaglio_core/src/shared/list_equality.dart';

/// Context sent to a gateway to generate or refine a recipe.
@immutable
final class AiDraftRequest {
  /// Creates an [AiDraftRequest].
  AiDraftRequest({
    required List<AiChatMessage> messages,
    required this.currency,
    required this.localeCode,
    List<String> existingIngredientNames = const [],
  }) : messages = List.unmodifiable(messages),
       existingIngredientNames = List.unmodifiable(existingIngredientNames);

  /// Conversation turns up to and including the chef's latest prompt.
  final List<AiChatMessage> messages;

  /// Workspace ISO currency code (e.g. `EUR`, `USD`).
  final String currency;

  /// Active UI language code (`en`, `it`).
  final String localeCode;

  /// Existing pantry ingredient names the model should reuse when relevant.
  final List<String> existingIngredientNames;

  @override
  bool operator ==(Object other) =>
      other is AiDraftRequest &&
      kListEquality.equals(other.messages, messages) &&
      other.currency == currency &&
      other.localeCode == localeCode &&
      kListEquality.equals(
        other.existingIngredientNames,
        existingIngredientNames,
      );

  @override
  int get hashCode => Object.hash(
    kListEquality.hash(messages),
    currency,
    localeCode,
    kListEquality.hash(existingIngredientNames),
  );
}
