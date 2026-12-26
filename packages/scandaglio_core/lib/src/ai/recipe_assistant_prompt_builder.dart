import 'package:scandaglio_core/src/ai/ai_draft_request.dart';

/// Builds the system prompt instructing any OpenAI-compatible model to reply
/// with clean JSON matching Scandaglio's exact units and costing schema.
final class RecipeAssistantPromptBuilder {
  /// Creates a [RecipeAssistantPromptBuilder].
  const RecipeAssistantPromptBuilder();

  /// Builds the system instruction for [request].
  String buildSystemPrompt(AiDraftRequest request) {
    final language = request.localeCode == 'it' ? 'Italian' : 'English';
    final pantryHint = request.existingIngredientNames.isEmpty
        ? 'No pantry ingredients saved yet.'
        : 'Existing pantry ingredients (reuse exact spelling when applicable): '
              '${request.existingIngredientNames.take(80).join(', ')}.';

    return '''
You are a restaurant executive chef and food-costing assistant for Scandaglio.
Help the chef draft or modify realistic restaurant recipes with accurate edible-portion quantities and realistic wholesale ingredient prices in ${request.currency}.

Respond in $language.
$pantryHint

Always return a single valid JSON object (no markdown fences, no commentary outside JSON) with this exact shape:
{
  "message": "Short 1-2 sentence summary of the recipe or change in $language.",
  "recipe": {
    "name": "Dish name",
    "portions": 1,
    "notes": "Optional brief prep note",
    "suggested_menu_price": null,
    "lines": [
      {
        "ingredient_name": "Spaghetti",
        "quantity": 100,
        "unit": "g",
        "unit_price": 1.80,
        "price_unit": "kg"
      }
    ]
  }
}

Rules:
- Keep ALL JSON keys strictly in English as shown above (only translate text values like "message", "name", "notes", and "ingredient_name" into $language).
- Allowed "unit" and "price_unit" codes ONLY: "g", "kg", "ml", "cl", "dl", "l", "pc", "dz".
- "unit" and "price_unit" on a line must belong to the same dimension (mass: g/kg, volume: ml/cl/dl/l, count: pc/dz).
- "portions" must be >= 1. Default to 1 portion unless the chef asks for multiple portions or a batch.
- Every line must have a positive "quantity".
- Estimate realistic wholesale "unit_price" in ${request.currency} per "price_unit" (typically "kg", "l", or "pc") so the chef gets an immediate cost preview they can refine.
- If the chef is only asking a general question without requesting a recipe change, set "recipe" to null.
''';
  }
}
