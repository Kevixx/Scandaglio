import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_tab.dart';
import 'package:scandaglio_app/shared/widgets/inline_editor_card.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_date_picker.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const phoneSize = Size(390, 844);

  group('ResponsiveHeader', () {
    testWidgets('lays out side-by-side when wide and stacks when cramped', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 600,
                child: ResponsiveHeader(
                  stackBelow: 380,
                  leading: const Text('Bought items'),
                  trailing: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Add item'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final wideTitle = tester.getRect(find.text('Bought items'));
      final wideButton = tester.getRect(find.text('Add item'));
      expect(wideTitle.width, greaterThan(200));
      expect(wideButton.left, greaterThan(wideTitle.right));

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: ResponsiveHeader(
                  stackBelow: 380,
                  leading: const Text('Bought items'),
                  trailing: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Add item'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final stackedTitle = tester.getRect(find.text('Bought items'));
      final stackedButton = tester.getRect(find.text('Add item'));
      expect(stackedTitle.width, greaterThan(200));
      expect(stackedTitle.height, lessThan(60));
      expect(stackedButton.top, greaterThanOrEqualTo(stackedTitle.bottom));
    });
  });

  group('Narrow phone (390x844) with 1.5x text scale', () {
    for (final localeCode in ['en', 'it']) {
      final isItalian = localeCode == 'it';

      testWidgets(
        'renders Purchases screen and Edit shopping list cleanly ($localeCode)',
        (tester) async {
          final harness = TestAppHarness(
            initialPreferences: AppPreferences(
              locale: Locale(localeCode),
              textScaleFactor: 1.5,
            ),
          );
          await harness.pump(tester, surfaceSize: phoneSize);

          // Load sample data so cards & edit dialogs are populated.
          final loadSampleLabel = isItalian
              ? 'Carica esempio Carbonara'
              : 'Load Carbonara sample';
          await tester.ensureVisible(find.text(loadSampleLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(loadSampleLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Switch to Purchases tab via bottom nav bar.
          final purchasesNavLabel = isItalian ? 'Acquisti' : 'Purchases';
          await tester.tap(find.text(purchasesNavLabel).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Verify PurchaseCard supplier title & ingredient name are not
          // vertically letter-stacked.
          final supplierLabel = isItalian ? 'Mercato locale' : 'Local Market';
          final supplierRect = tester.getRect(find.text(supplierLabel));
          expect(supplierRect.width, greaterThan(150));
          expect(supplierRect.height, lessThan(70));

          final spaghettiRect = tester.getRect(find.text('Spaghetti'));
          expect(spaghettiRect.width, greaterThan(100));
          expect(spaghettiRect.height, lessThan(70));

          // Edit and Delete icons sit aligned to the right edge of PurchaseCard
          // on narrow phones too.
          final editIconRect = tester.getRect(
            find.byIcon(Icons.edit_outlined).first,
          );
          final deleteIconRect = tester.getRect(
            find.byIcon(Icons.delete_outline).first,
          );
          expect(editIconRect.center.dx, greaterThan(phoneSize.width / 2));
          expect(deleteIconRect.center.dx, greaterThan(editIconRect.center.dx));

          // Open Edit shopping list inline (no overlay AlertDialog).
          await tester.tap(find.byIcon(Icons.edit_outlined).first);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AlertDialog), findsNothing);

          final editorRect = tester.getRect(find.byType(InlineEditorCard));
          final headingLabel = isItalian
              ? 'Articoli acquistati'
              : 'Bought items';
          final headingFinder = find.text(headingLabel);
          await tester.ensureVisible(headingFinder);
          await tester.pumpAndSettle();

          final headingRect = tester.getRect(headingFinder);
          expect(headingRect.width, greaterThan(180));
          expect(headingRect.height, lessThan(70));

          // Unified Add item button sits inside the inline editor (no separate
          // Create ingredient button) and inserts new slots at the top.
          final addLineLabel = isItalian ? 'Aggiungi articolo' : 'Add item';
          final createIngLabel = isItalian
              ? 'Crea ingrediente'
              : 'Create ingredient';
          expect(find.text(createIngLabel), findsNothing);
          final addLineRect = tester.getRect(find.text(addLineLabel));
          expect(addLineRect.right, lessThanOrEqualTo(editorRect.right));

          // Packs (qty) field gets generous width (never cramped to "Pa...").
          final packsLabel = isItalian ? 'Confezioni (n.)' : 'Packs (qty)';
          final packsField = find.ancestor(
            of: find.text(packsLabel),
            matching: find.byType(TextField),
          );
          await tester.ensureVisible(packsField.first);
          await tester.pumpAndSettle();
          expect(tester.getSize(packsField.first).width, greaterThan(110));

          // Date picker dialog leaves comfortable bottom margin below Cancel
          // and OK buttons.
          final dateIcon = find.byIcon(Icons.calendar_today_outlined);
          await tester.ensureVisible(dateIcon);
          await tester.pumpAndSettle();
          await tester.tap(dateIcon);
          await tester.pumpAndSettle();
          final dialogRect = tester.getRect(find.byType(Dialog));
          final okButton = find.descendant(
            of: find.byType(ScandaglioDatePickerDialog),
            matching: find.byType(FilledButton),
          );
          final cancelButton = find.descendant(
            of: find.byType(ScandaglioDatePickerDialog),
            matching: find.byType(TextButton),
          );
          expect(
            dialogRect.bottom - tester.getRect(okButton).bottom,
            greaterThanOrEqualTo(14),
          );
          expect(
            dialogRect.bottom - tester.getRect(cancelButton).bottom,
            greaterThanOrEqualTo(14),
          );
          await tester.tap(okButton);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'renders Recipes, inline RecipeEditorCard, detail tabs, Ingredients, '
        'Settings, and Guide without overflow ($localeCode)',
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
        (tester) async {
          final harness = TestAppHarness(
            initialPreferences: AppPreferences(
              locale: Locale(localeCode),
              textScaleFactor: 1.5,
            ),
            releaseFeed: FakeReleaseFeedReader(
              release: ReleaseInfo(
                tagName: 'v0.9.0',
                version: SemanticVersion(0, 9, 0),
                htmlUrl: Uri.parse('https://example.com/releases/v0.9.0'),
                publishedAt: DateTime.utc(2026, 12, 28),
              ),
            ),
            initialSyncConfig: const SyncConfig(
              url: 'https://demo.supabase.co',
              publishableKey: 'sb_publishable_demo',
            ),
          );
          await harness.pump(tester, surfaceSize: phoneSize);

          // AppBar titles stay left-aligned (even on iOS) while buttons stay
          // right-aligned.
          final recipesTitleText = isItalian ? 'Ricette' : 'Recipes';
          final appBarTitleRect = tester.getRect(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text(recipesTitleText),
            ),
          );
          final appBarAddRect = tester.getRect(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text(isItalian ? 'Nuova ricetta' : 'New recipe'),
            ),
          );
          expect(appBarTitleRect.left, lessThan(40));
          expect(appBarAddRect.right, greaterThan(phoneSize.width - 40));

          final loadSampleLabel = isItalian
              ? 'Carica esempio Carbonara'
              : 'Load Carbonara sample';
          await tester.ensureVisible(find.text(loadSampleLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(loadSampleLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Recipe list card title gets generous horizontal space.
          final recipeTitleRect = tester.getRect(
            find.text('Spaghetti alla carbonara'),
          );
          expect(recipeTitleRect.width, greaterThan(180));

          // Open New Recipe inline editor and verify ingredients heading fits.
          final addRecipeLabel = isItalian ? 'Nuova ricetta' : 'New recipe';
          await tester.tap(find.text(addRecipeLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AlertDialog), findsNothing);

          final linesHeading = isItalian
              ? 'Ingredienti (quantità utili / pulite)'
              : 'Ingredients (usable / cleaned amounts)';
          await tester.ensureVisible(find.text(linesHeading));
          await tester.pumpAndSettle();
          final linesRect = tester.getRect(find.text(linesHeading));
          expect(linesRect.width, greaterThan(180));

          final cancelLabel = isItalian ? 'Annulla' : 'Cancel';
          await tester.ensureVisible(find.text(cancelLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(cancelLabel));
          await tester.pumpAndSettle();

          // Open recipe detail & visit all three tabs.
          await tester.ensureVisible(find.text('Spaghetti alla carbonara'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Spaghetti alla carbonara'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Tap Guanciale in Cost & scaling to verify inline editor renders
          // cleanly on 390px phone at 1.5x text scale (no AlertDialog).
          await tester.scrollUntilVisible(
            find.text('Guanciale'),
            200,
            scrollable: find
                .descendant(
                  of: find.byType(CostingTab),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Guanciale'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AlertDialog), findsNothing);
          await tester.ensureVisible(find.text(cancelLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(cancelLabel));
          await tester.pumpAndSettle();

          final pricingTab = isItalian
              ? 'Prezzo e guadagno'
              : 'Pricing & profit';
          // At 1.5x text scale on 390px phone, the TabBar switches to
          // horizontally scrollable so Italian/English tab titles never clip.
          expect(
            tester.widget<TabBar>(find.byType(TabBar)).isScrollable,
            isTrue,
          );
          await tester.ensureVisible(find.text(pricingTab));
          await tester.pumpAndSettle();
          await tester.tap(find.text(pricingTab));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Tap Use default (30%) directly under Food cost (%) on 390px phone
          // at 1.5x text scale and verify it populates Food cost (%) cleanly.
          final useDefaultLabel = isItalian
              ? 'Usa predefinito (30%)'
              : 'Use default (30%)';
          await tester.ensureVisible(find.text(useDefaultLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(useDefaultLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final foodCostField = tester.widget<TextField>(
            find.widgetWithText(TextField, 'Food cost (%)'),
          );
          expect(foodCostField.controller?.text, '30');

          // Verify Save menu price button sits aligned to the right edge.
          final saveMenuLabel = isItalian ? 'Salva prezzo' : 'Save menu price';
          await tester.ensureVisible(find.text(saveMenuLabel));
          await tester.pumpAndSettle();
          final saveMenuRect = tester.getRect(find.text(saveMenuLabel));
          expect(saveMenuRect.center.dx, greaterThan(phoneSize.width / 2));

          final stockTab = isItalian ? 'Scorte e avanzi' : 'Stock & leftovers';
          await tester.ensureVisible(find.text(stockTab));
          await tester.pumpAndSettle();
          await tester.tap(find.text(stockTab));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Ingredients screen + inline IngredientEditorCard.
          final ingredientsNav = isItalian ? 'Ingredienti' : 'Ingredients';
          await tester.tap(find.text(ingredientsNav).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final addIngredientLabel = isItalian
              ? 'Nuovo ingrediente'
              : 'New ingredient';
          await tester.tap(find.text(addIngredientLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(AlertDialog), findsNothing);
          await tester.ensureVisible(find.text(cancelLabel));
          await tester.pumpAndSettle();
          await tester.tap(find.text(cancelLabel));
          await tester.pumpAndSettle();

          // Settings screen with update card, kitchen defaults, sync card.
          final settingsNav = isItalian ? 'Impostazioni' : 'Settings';
          await tester.tap(find.text(settingsNav).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final updateTitle = isItalian
              ? 'App e aggiornamenti'
              : 'App & updates';
          final updateTitleRect = tester.getRect(find.text(updateTitle));
          expect(updateTitleRect.width, greaterThan(180));
          expect(updateTitleRect.height, lessThan(70));

          // Guide screen.
          final guideNav = isItalian ? 'Guida' : 'Guide';
          await tester.tap(find.text(guideNav).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
