import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

void main() {
  group('RecipeAssistantPromptBuilder', () {
    const builder = RecipeAssistantPromptBuilder();

    test('includes language, currency, and existing pantry names', () {
      final prompt = builder.buildSystemPrompt(
        AiDraftRequest(
          messages: const [
            AiChatMessage(role: AiChatRole.user, text: 'Draft a tiramisu'),
          ],
          currency: 'EUR',
          localeCode: 'it',
          existingIngredientNames: const ['Mascarpone', 'Savoiardi'],
        ),
      );

      expect(prompt, contains('Italian'));
      expect(prompt, contains('EUR'));
      expect(prompt, contains('Mascarpone, Savoiardi'));
    });

    test('handles English locale and empty pantry cleanly', () {
      final request = AiDraftRequest(
        messages: const [
          AiChatMessage(role: AiChatRole.user, text: 'Smash burger'),
        ],
        currency: 'USD',
        localeCode: 'en',
      );
      final prompt = builder.buildSystemPrompt(request);

      expect(prompt, contains('English'));
      expect(prompt, contains('USD'));
      expect(prompt, contains('No pantry ingredients saved yet.'));
      expect(
        request,
        equals(
          AiDraftRequest(
            messages: const [
              AiChatMessage(role: AiChatRole.user, text: 'Smash burger'),
            ],
            currency: 'USD',
            localeCode: 'en',
          ),
        ),
      );
      expect(request.hashCode, isNonZero);
    });
  });

  group('RecipeAssistantParser', () {
    const parser = RecipeAssistantParser();

    test('parses clean JSON with exact Decimal values and unit prices', () {
      const raw = '''
{
  "message": "Here is a classic 8-portion Tiramisu.",
  "recipe": {
    "name": "Tiramisu",
    "portions": 8,
    "notes": "Chill overnight.",
    "suggested_menu_price": "7.50",
    "q_factor_percent": 3,
    "target_food_cost_percent": 25,
    "lines": [
      {
        "ingredient_name": "Mascarpone",
        "quantity": 500,
        "unit": "g",
        "unit_price": 8.5,
        "price_unit": "kg"
      },
      {
        "ingredient_name": "Eggs",
        "quantity": 4,
        "unit": "pcs",
        "unit_price": 0.35,
        "price_unit": "pc"
      },
      {
        "ingredient_name": "Espresso",
        "quantity": 250,
        "unit": "ml",
        "unit_price": "4,00",
        "price_unit": "liters"
      }
    ]
  }
}
''';

      final response = parser.parse(raw, currency: 'EUR');
      expect(
        response.assistantMessage,
        'Here is a classic 8-portion Tiramisu.',
      );
      final draft = response.draft;
      expect(draft, isNotNull);
      expect(draft!.name, 'Tiramisu');
      expect(draft.portions, Decimal.fromInt(8));
      expect(draft.notes, 'Chill overnight.');
      expect(draft.suggestedMenuPrice, Money.parse('7.50', 'EUR'));
      expect(draft.qFactor, Percentage.fromPercent(Decimal.fromInt(3)));
      expect(draft.targetFoodCost, Percentage.fromPercent(Decimal.fromInt(25)));
      expect(draft.lines, hasLength(3));
      expect(
        draft.lines[0],
        AiRecipeLineDraft(
          ingredientName: 'Mascarpone',
          quantity: Quantity(Decimal.fromInt(500), Unit.gram),
          unitPrice: Money.parse('8.5', 'EUR'),
          priceUnit: Unit.kilogram,
        ),
      );
      expect(draft.lines[1].quantity.unit, Unit.piece);
      expect(draft.lines[2].priceUnit, Unit.litre);
      expect(draft.lines[2].unitPrice, Money.parse('4.00', 'EUR'));

      // Verify value equality & hashCode across AI domain types.
      expect(response, equals(parser.parse(raw, currency: 'EUR')));
      expect(response.hashCode, parser.parse(raw, currency: 'EUR').hashCode);
      expect(draft.hashCode, isNonZero);
      expect(draft.lines[0].hashCode, isNonZero);
      final msg = AiChatMessage(
        role: AiChatRole.assistant,
        text: response.assistantMessage,
        draft: draft,
      );
      expect(
        msg,
        AiChatMessage(
          role: AiChatRole.assistant,
          text: response.assistantMessage,
          draft: draft,
        ),
      );
      expect(msg.hashCode, isNonZero);
    });

    test(
      'strips <think> tags, unwraps markdown fences, and normalizes aliases',
      () {
        const raw = '''
<think>Let me calculate proportions carefully...</think>
Sure! Here is your JSON:
```json
{
  "message": "Drafted pasta.",
  "recipe": {
    "name": "Cacio e Pepe",
    "portions": 0,
    "lines": [
      {"name": "Tonnarelli", "quantity": 120, "unit": "grams", "unit_price": 3, "price_unit": "l"},
      {"ingredient_name": "Pecorino", "quantity": 40, "unit": "gr", "unit_price": 22, "price_unit": "chili"},
      {"ingredient_name": "Invalid Zero", "quantity": 0, "unit": "g"},
      {"ingredient_name": "Cream", "quantity": 5, "unit": "cl"},
      {"ingredient_name": "Broth", "quantity": 1, "unit": "dl"},
      {"ingredient_name": "Rolls", "quantity": 1, "unit": "dozen", "unit_price": 6, "price_unit": "dz"},
      {"ingredient_name": "Mystery", "quantity": 2, "unit": "pinch", "unit_price": 1}
    ]
  }
}
```
''';

        final response = parser.parse(raw, currency: 'EUR');
        final draft = response.draft!;
        // portions <= 0 safely clamped to 1
        expect(draft.portions, Decimal.one);
        // invalid zero-qty line dropped
        expect(draft.lines, hasLength(6));
        // mismatched price_unit ('l' on 'g') corrected to dimension default
        expect(draft.lines[0].priceUnit, Unit.kilogram);
        expect(draft.lines[1].priceUnit, Unit.kilogram);
        expect(draft.lines[2].quantity.unit, Unit.centilitre);
        expect(draft.lines[2].unitPrice, isNull);
        expect(draft.lines[3].quantity.unit, Unit.decilitre);
        expect(draft.lines[4].quantity.unit, Unit.dozen);
        expect(draft.lines[4].priceUnit, Unit.dozen);
        expect(draft.lines[5].quantity.unit, Unit.gram);
        expect(draft.lines[5].priceUnit, Unit.kilogram);
      },
    );

    test('supports bare recipe, null recipe, and plain text fallback', () {
      // Bare recipe JSON without outer envelope
      const bare =
          '{"name": "Broth", "portions": 2, "lines": '
          '[{"ingredient_name": "Water", "quantity": 1, '
          '"unit": "l", "unit_price": 0}]}';
      final bareRes = parser.parse(bare, currency: 'EUR');
      expect(bareRes.assistantMessage, 'Broth');
      expect(bareRes.draft?.lines.single.quantity.unit, Unit.litre);
      expect(bareRes.draft?.lines.single.priceUnit, Unit.litre);

      // General question reply (recipe: null)
      const noRecipe =
          '{"message": "Try 28% food cost for pasta.", "recipe": null}';
      final chatOnly = parser.parse(noRecipe, currency: 'EUR');
      expect(chatOnly.assistantMessage, 'Try 28% food cost for pasta.');
      expect(chatOnly.draft, isNull);

      // Unstructured plain text reply (non-JSON)
      final plain = parser.parse(
        'Plain chef advice without JSON.',
        currency: 'EUR',
      );
      expect(plain.assistantMessage, 'Plain chef advice without JSON.');
      expect(plain.draft, isNull);

      // Invalid JSON inside braces falls back cleanly
      final malformed = parser.parse('Oops {not: valid json}', currency: 'EUR');
      expect(malformed.draft, isNull);
      expect(malformed.assistantMessage, 'Oops {not: valid json}');

      // Recipe with empty lines ignored
      final emptyLines = parser.parse(
        '{"message": "Empty", "recipe": {"name": "Empty", "lines": []}}',
        currency: 'EUR',
      );
      expect(emptyLines.draft, isNull);
    });
  });
}
