import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('AI recipe assistant & switchable provider settings (US-308)', () {
    testWidgets(
      'switches provider in Settings, tests connection, drafts recipe via AI, '
      'modifies it in Recipe Editor, and saves recipe + new ingredients',
      (tester) async {
        final aiDraft = AiRecipeDraft(
          name: 'Tiramisu',
          portions: Decimal.fromInt(8),
          notes: 'Chill overnight.',
          lines: [
            AiRecipeLineDraft(
              ingredientName: 'Mascarpone',
              quantity: Quantity(Decimal.fromInt(500), Unit.gram),
              unitPrice: Money.parse('9.00', 'EUR'),
              priceUnit: Unit.kilogram,
            ),
            AiRecipeLineDraft(
              ingredientName: 'Savoiardi',
              quantity: Quantity(Decimal.fromInt(300), Unit.gram),
              unitPrice: Money.parse('5.00', 'EUR'),
              priceUnit: Unit.kilogram,
            ),
          ],
        );

        final gateway = FakeRecipeAssistantGateway(
          response: AiDraftResponse(
            assistantMessage: 'Drafted an 8-portion Tiramisu.',
            draft: aiDraft,
          ),
        );
        final harness = TestAppHarness(aiGateway: gateway);
        await harness.pump(tester, initialLocation: '/settings');

        // Scroll to AI recipe assistant card in Settings.
        await tester.drag(find.byType(ListView).last, const Offset(0, -1400));
        await tester.pumpAndSettle();
        expect(find.text('AI recipe assistant'), findsOneWidget);

        // Switch preset to Featherless.ai and pick a suggested model chip.
        await tester.ensureVisible(find.text('Google Gemini (free tier)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Google Gemini (free tier)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Featherless.ai').last);
        await tester.pumpAndSettle();

        expect(
          find.text('deepseek-ai/DeepSeek-V4.1-Flash'),
          findsOneWidget,
        );
        await tester.tap(find.text('deepseek-ai/DeepSeek-V4.1-Flash'));
        await tester.pumpAndSettle();

        // Enter API key and click Test connection.
        await tester.enterText(
          find.widgetWithText(
            TextField,
            'API key (stored on this device only)',
          ),
          'fl_test_key',
        );
        await tester.ensureVisible(find.text('Test connection'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Test connection'));
        await tester.pumpAndSettle();

        expect(gateway.testCalls, 1);
        expect(find.text('Connected'), findsOneWidget);
        final savedConfig = await harness.aiConfigStore.load();
        expect(savedConfig?.preset, AiProviderPreset.featherless);
        expect(savedConfig?.model, 'deepseek-ai/DeepSeek-V4.1-Flash');
        expect(savedConfig?.apiKey, 'fl_test_key');

        // Navigate to Recipes and launch AI draft.
        await tester.tap(find.text('Recipes').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('AI draft'));
        await tester.pumpAndSettle();

        expect(find.text('Classic Tiramisu for 8 portions'), findsOneWidget);
        await tester.tap(find.text('Classic Tiramisu for 8 portions'));
        await tester.pumpAndSettle();

        expect(gateway.requests, hasLength(1));
        expect(find.text('Drafted an 8-portion Tiramisu.'), findsOneWidget);
        expect(find.text('Edit & save recipe'), findsOneWidget);

        // Hand off draft to Recipe Editor, tweak name, and save.
        await tester.tap(find.text('Edit & save recipe'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('New recipe'),
          ),
          findsOneWidget,
        );
        expect(find.text('Tiramisu'), findsOneWidget);
        expect(find.text('Mascarpone'), findsOneWidget);
        expect(find.text('Savoiardi'), findsOneWidget);

        // Chef easily modifies the AI-drafted dish name before saving.
        await tester.enterText(
          find.widgetWithText(TextField, 'Recipe name'),
          'House Tiramisu',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await tester.pumpAndSettle();

        // Saved recipe opens directly with auto-created ingredients in pantry.
        expect(find.text('House Tiramisu'), findsOneWidget);
        await tester.tap(find.text('Ingredients').first);
        await tester.pumpAndSettle();
        expect(find.text('Mascarpone'), findsOneWidget);
        expect(find.text('Savoiardi'), findsOneWidget);
      },
    );

    testWidgets(
      'supports keyless Ollama in Italian on phone and surfaces localized '
      'errors cleanly',
      (tester) async {
        final gateway = FakeRecipeAssistantGateway(
          error: const AiGatewayException(AiErrorCode.rateLimited),
        );
        final harness = TestAppHarness(
          initialPreferences: const AppPreferences(locale: Locale('it')),
          initialAiConfig: AiEndpointConfig.forPreset(AiProviderPreset.ollama),
          aiGateway: gateway,
        );
        await harness.pump(tester, surfaceSize: const Size(390, 844));

        // Phone AppBar shows compact sparkle icon button for AI draft.
        await tester.tap(find.byTooltip('Bozza AI'));
        await tester.pumpAndSettle();

        expect(find.text('Assistente ricette AI'), findsOneWidget);
        expect(
          find.text('Tiramisù classico per 8 porzioni'),
          findsOneWidget,
        );

        await tester.tap(find.text('Tiramisù classico per 8 porzioni'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Limite del piano gratuito raggiunto'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'prompts signed-out users to sign in when built-in Scandaglio Cloud AI '
      'is active',
      (tester) async {
        const cloudSync = SyncConfig(
          url: 'https://demo.supabase.co',
          publishableKey: 'sb_publishable_demo',
        );
        final harness = TestAppHarness(
          initialSyncConfig: cloudSync,
          initialAiConfig: AiEndpointConfig.forPreset(
            AiProviderPreset.supabaseEndpoint,
          ),
        );
        await harness.pump(tester, initialLocation: '/settings');

        await tester.drag(find.byType(ListView).last, const Offset(0, -1400));
        await tester.pumpAndSettle();
        expect(find.text('Sign in to use'), findsOneWidget);

        await tester.tap(find.text('Recipes').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('AI draft'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Sign in to your Scandaglio account'),
          findsOneWidget,
        );
        expect(find.text('Sign in'), findsOneWidget);
      },
    );
  });
}
