import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/desktop_sidebar.dart';
import 'package:scandaglio_app/app/mobile_bottom_nav_bar.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_line_inline_editor.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_recipe_inline_editors.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_tab.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_calculator_card.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_view.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_node_card.dart';
import 'package:scandaglio_app/features/guide/presentation/price_breakdown_chart.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_editor_card.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_editor_row.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_app/shared/widgets/language_flag.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_logo.dart';
import 'package:scandaglio_app/shared/widgets/usable_yield_field.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets(
    'loads Carbonara sample and verifies costing, pricing, formulas, stock',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      // Desktop breakpoint shows DesktopSidebar, ScandaglioLogo, SelectionArea.
      expect(find.byType(DesktopSidebar), findsOneWidget);
      expect(find.byType(ScandaglioLogo), findsWidgets);
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.text('No recipes yet'), findsOneWidget);

      // Seed the worked example from DOMAIN.md.
      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();

      expect(find.text('Spaghetti alla carbonara'), findsOneWidget);
      expect(find.text('€2.04'), findsOneWidget);
      expect(find.text('€9.96'), findsOneWidget);
      expect(find.textContaining('17.0%'), findsOneWidget);
      expect(find.textContaining('10 portions'), findsOneWidget);
      expect(find.textContaining('Margin'), findsNothing);

      // Open Recipe Detail -> Hero bar + Cost & scaling tab.
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      expect(find.text('Top cost'), findsOneWidget);
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.byType(MathFormulaBlock), findsOneWidget);

      // Q-factor KPI tile uses concise label and matches sibling tile height.
      expect(find.text('Q-factor (3%)'), findsOneWidget);
      final costingKpis = find.descendant(
        of: find.byType(CostingTab),
        matching: find.byType(KpiTile),
      );
      expect(costingKpis, findsNWidgets(3));
      final costTileRect = tester.getRect(costingKpis.at(0));
      final batchTileRect = tester.getRect(costingKpis.at(1));
      final qFactorTileRect = tester.getRect(costingKpis.at(2));
      expect(qFactorTileRect.height, closeTo(costTileRect.height, 0.5));
      expect(batchTileRect.height, closeTo(costTileRect.height, 0.5));
      expect(qFactorTileRect.width, lessThanOrEqualTo(batchTileRect.width));

      // Scale to 10 portions via Target portions field (no preset chips).
      expect(find.byType(ChoiceChip), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Target portions'),
        '10',
      );
      await tester.pumpAndSettle();
      expect(find.text('€20.39'), findsWidgets);

      // On desktop width all three tab titles fit, so TabBar stays full-width.
      expect(tester.widget<TabBar>(find.byType(TabBar)).isScrollable, isFalse);

      // Switch to Pricing & profit tab (unified interconnected calculator).
      await tester.tap(find.text('Pricing & profit'));
      await tester.pumpAndSettle();

      expect(find.text('Add % on cost'), findsNothing);
      expect(find.text('Added % on cost'), findsNothing);
      expect(find.text('€12.00'), findsWidgets);
      expect(find.text('€9.96'), findsWidgets);
      expect(find.textContaining('Margin'), findsNothing);
      expect(find.byType(MathFormulaBlock), findsOneWidget);

      // VAT KPI tile with compact help icon matches sibling KPI tile heights.
      final pricingKpis = find.descendant(
        of: find.byType(PricingCalculatorCard),
        matching: find.byType(KpiTile),
      );
      expect(pricingKpis, findsNWidgets(4));
      expect(
        tester.getRect(pricingKpis.at(3)).height,
        closeTo(tester.getRect(pricingKpis.at(2)).height, 0.5),
      );

      // Food cost % starts synced with €12.00 menu price (17.0% at 0% VAT).
      final menuField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Menu price incl. VAT (EUR)'),
      );
      final foodCostField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Food cost (%)'),
      );
      expect(menuField.controller?.text, '12.00');
      expect(foodCostField.controller?.text, '17');

      // Editing Food cost % to 28% immediately updates Menu price to €7.28.
      await tester.enterText(
        find.widgetWithText(TextField, 'Food cost (%)'),
        '28',
      );
      await tester.pumpAndSettle();
      expect(menuField.controller?.text, '7.28');
      expect(find.text('€7.28'), findsWidgets);

      // Editing Menu price to €10.00 immediately updates Food cost % to 20.4%.
      await tester.enterText(
        find.widgetWithText(TextField, 'Menu price incl. VAT (EUR)'),
        '10',
      );
      await tester.pumpAndSettle();
      expect(foodCostField.controller?.text, '20.4');

      // No food-cost percentage preset chips — only the direct input field.
      expect(find.byType(ChoiceChip), findsNothing);

      // Re-entering 28% in Food cost (%) updates Menu price to 7.28 and saves.
      await tester.enterText(
        find.widgetWithText(TextField, 'Food cost (%)'),
        '28',
      );
      await tester.pumpAndSettle();
      expect(menuField.controller?.text, '7.28');

      await tester.ensureVisible(find.text('Save menu price'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save menu price'));
      await tester.pumpAndSettle();
      expect(find.text('Menu price updated.'), findsOneWidget);

      // Switch to Stock & leftovers tab.
      await tester.tap(find.text('Stock & leftovers'));
      await tester.pumpAndSettle();

      expect(find.text('10 portions'), findsWidgets);
      expect(find.text('Runs out first'), findsWidgets);
      expect(find.text('500 g'), findsWidgets);
      expect(find.byType(MathFormulaBlock), findsOneWidget);

      // Plan 12 portions -> shows shortage on Spaghetti.
      await tester.enterText(
        find.widgetWithText(TextField, 'Portions to make'),
        '12',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Short by'), findsOneWidget);
    },
  );

  testWidgets('switches language EN <-> IT and Light <-> Dark themes live', (
    tester,
  ) async {
    final harness = TestAppHarness(
      initialPreferences: const AppPreferences(
        themeMode: ThemeMode.light,
        locale: Locale('en'),
      ),
    );
    await harness.pump(tester);

    await tester.tap(find.text('Load Carbonara sample'));
    await tester.pumpAndSettle();
    expect(find.text('Recipes & plate costing'), findsOneWidget);

    // Switch to Italian using the vector flag (no EN/IT text labels).
    expect(find.text('IT'), findsNothing);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is LanguageFlag && w.languageCode == 'it',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ricette e food cost'), findsOneWidget);
    expect(find.text('Come funziona'), findsWidgets);
    // Italian locale currency formatting (comma decimal, trailing €).
    expect(find.textContaining('2,04'), findsOneWidget);

    // Toggle dark theme from sidebar button.
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(
      (await harness.preferencesStore.load()).themeMode,
      ThemeMode.dark,
    );
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    // Open Italian Guide screen and verify workflow diagram + chart + math
    // formulas (with raw .mmd code toggle removed for normal users).
    await tester.tap(find.text('Come funziona').first);
    await tester.pumpAndSettle();
    expect(find.text('Come funziona Scandaglio'), findsOneWidget);
    expect(find.byType(MermaidFlowchartView), findsOneWidget);
    expect(find.text('Salvataggio auto ↔ costi e resa'), findsOneWidget);
    expect(find.text('Prezzi pagati e scorte'), findsOneWidget);
    expect(find.text('Bozza AI'), findsOneWidget);
    expect(find.byType(PriceBreakdownChart), findsOneWidget);
    expect(find.text('Mostra .mmd'), findsNothing);

    await tester.scrollUntilVisible(
      find.text("Formule usate nell'app"),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Formule usate nell'app"), findsOneWidget);
    expect(find.byType(MathFormulaBlock), findsWidgets);

    // Open Italian Settings screen and switch back to Light & English.
    await tester.tap(find.text('Impostazioni'));
    await tester.pumpAndSettle();
    expect(find.text('Aspetto e lingua'), findsOneWidget);
    await tester.tap(find.text('Chiaro'));
    await tester.pumpAndSettle();
    expect((await harness.preferencesStore.load()).themeMode, ThemeMode.light);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance & language'), findsOneWidget);
  });

  testWidgets('runs full Carbonara flow directly under Italian locale', (
    tester,
  ) async {
    final harness = TestAppHarness(
      initialPreferences: const AppPreferences(locale: Locale('it')),
    );
    await harness.pump(tester);

    expect(find.text('Nessuna ricetta'), findsOneWidget);
    await tester.tap(find.text('Carica esempio Carbonara'));
    await tester.pumpAndSettle();

    expect(find.text('Spaghetti alla carbonara'), findsOneWidget);
    expect(find.textContaining('10 porzioni'), findsOneWidget);
    expect(AppLocalizations.supportedLocales, contains(const Locale('it')));
  });

  testWidgets(
    'creates, edits, blocks in-use delete, and deletes unused items',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/ingredients');

      await tester.tap(find.text('New ingredient').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'Tomatoes',
      );
      // Advanced fields (yield, category, conversions) start collapsed.
      await tester.tap(
        find.text('Advanced options (waste %, category, unit conversions)'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable yield (%)'),
        '85,5',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Tomatoes'), findsOneWidget);
      expect(find.text('Yield 85.5%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'San Marzano Tomatoes',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('San Marzano Tomatoes'), findsOneWidget);

      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Supplier / store (optional)'),
        'Mercato',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)'),
        'San Marzano Tomatoes',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Packs (qty)'),
        '2',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Pack size (kg)'),
        '2.5',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)'),
        '15,00',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('2 × 2.5 kg = 5 kg'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Mercato'), findsOneWidget);
      expect(find.text('€15.00'), findsWidgets);

      await tester.tap(find.text('Ingredients'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Paid €3.00/kg → Usable'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cannot delete'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('San Marzano Tomatoes'), findsOneWidget);

      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No purchases recorded'), findsOneWidget);

      await tester.tap(find.text('Ingredients'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No ingredients yet'), findsOneWidget);
    },
  );

  testWidgets('creates a multi-portion recipe and updates workspace settings', (
    tester,
  ) async {
    final harness = TestAppHarness();
    await harness.pump(tester, initialLocation: '/ingredients');

    await tester.tap(find.text('Load Carbonara sample'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New recipe'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Recipe name'),
      'Cacio e pepe',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Portions yielded'),
      '4',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Ingredient (pick or type new)'),
      'Spaghetti',
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity'),
      '400',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Cacio e pepe'), findsOneWidget);
    expect(find.text('€0.24'), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    final vatField = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Default VAT / IVA (%)'),
    );
    final qFactorField = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Default Q-factor (%)'),
    );
    expect(vatField.controller?.text, '0');
    expect(qFactorField.controller?.text, '0');
    await tester.enterText(
      find.widgetWithText(TextField, 'Restaurant / workspace name'),
      'Trattoria da Marco',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Default VAT / IVA (%)'),
      '10',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    // Save sits at the bottom-right below the costing method field.
    expect(
      tester.getTopLeft(find.text('Save')).dy,
      greaterThan(
        tester.getBottomLeft(find.text('Ingredient costing method')).dy,
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Workspace settings saved.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Currency (ISO code, e.g. EUR)'),
      'EURO',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a 3-letter ISO currency code (e.g. EUR).'),
      findsOneWidget,
    );
  });

  testWidgets(
    'adapts navigation to centered MobileBottomNavBar & multiplies text size '
    '(US-706)',
    (tester) async {
      final harness = TestAppHarness(
        initialPreferences: const AppPreferences(locale: Locale('it')),
      );
      await harness.pump(tester, surfaceSize: const Size(390, 844));

      expect(find.byType(MobileBottomNavBar), findsOneWidget);
      expect(find.byType(DesktopSidebar), findsNothing);
      expect(
        find.descendant(
          of: find.byType(MobileBottomNavBar),
          matching: find.text('Ricette'),
        ),
        findsOneWidget,
      );
      expect(find.text('Guida'), findsOneWidget);
      expect(find.text('Impostazioni'), findsOneWidget);
      expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
      expect(AppLocalizations.supportedLocales, contains(const Locale('it')));

      // Open Settings on phone and multiply text size via bordered A+/A- &
      // slider (preset multiplier buttons are removed).
      await tester.tap(find.text('Impostazioni'));
      await tester.pumpAndSettle();
      expect(find.text('Dimensione testo'), findsOneWidget);
      expect(find.text('1,15×'), findsNothing);
      expect(find.text('1,3×'), findsNothing);

      final increaseBtn = find.byTooltip('Aumenta dimensione testo');
      await tester.ensureVisible(increaseBtn);
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(increaseBtn);
        await tester.pumpAndSettle();
      }

      expect(
        (await harness.preferencesStore.load()).textScaleFactor,
        closeTo(1.5, 0.01),
      );
      final scaledContext = tester.element(find.text('Dimensione testo'));
      expect(
        MediaQuery.textScalerOf(scaledContext).scale(1),
        closeTo(1.5, 0.01),
      );

      // Decrease by 0.1x via bordered A- button -> 1.4x, then Reset -> 1x.
      await tester.tap(find.byTooltip('Riduci dimensione testo'));
      await tester.pumpAndSettle();
      expect(
        (await harness.preferencesStore.load()).textScaleFactor,
        closeTo(1.4, 0.01),
      );

      await tester.tap(find.text('Ripristina'));
      await tester.pumpAndSettle();
      expect((await harness.preferencesStore.load()).textScaleFactor, 1.0);
    },
  );

  testWidgets(
    'uses one Food cost % field with Use default populating it live',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pricing & profit'));
      await tester.pumpAndSettle();

      // No separate target badge, editor, or preset chips — just one Food cost
      // field paired with Use default (30%).
      expect(find.text('Target food cost % for this recipe'), findsNothing);
      expect(find.text('Default: 30%'), findsNothing);
      expect(find.text('Recipe target food cost (%)'), findsNothing);
      expect(find.text('Save target'), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('Use default (30%)'), findsOneWidget);
      expect(find.text('Within your 30% food cost target.'), findsOneWidget);

      final foodCostFinder = find.widgetWithText(TextField, 'Food cost (%)');
      final menuFinder = find.widgetWithText(
        TextField,
        'Menu price incl. VAT (EUR)',
      );

      // Typing 15% directly in Food cost (%) computes the matching menu price.
      await tester.enterText(foodCostFinder, '15');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(foodCostFinder).controller?.text, '15');
      expect(tester.widget<TextField>(menuFinder).controller?.text, '13.60');

      // Typing an invalid percentage shows validation feedback.
      await tester.enterText(foodCostFinder, '105');
      await tester.pumpAndSettle();
      expect(
        find.text('Percentage is outside the allowed range.'),
        findsOneWidget,
      );

      // Typing 40% flags above the 30% workspace default.
      await tester.enterText(foodCostFinder, '40');
      await tester.pumpAndSettle();
      expect(find.text('Above your 30% food cost target.'), findsOneWidget);

      // Tapping Use default (30%) inputs 30 into the same Food cost (%) field
      // and live-updates Menu price incl. VAT (€2.04 ÷ 30% = €6.80 at 0% VAT).
      await tester.ensureVisible(find.text('Use default (30%)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use default (30%)'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(foodCostFinder).controller?.text, '30');
      expect(tester.widget<TextField>(menuFinder).controller?.text, '6.80');
      expect(find.text('Within your 30% food cost target.'), findsOneWidget);

      // Button stays in place (disabled) once Food cost (%) equals default.
      final useDefaultButton = tester.widget<TextButton>(
        find.ancestor(
          of: find.text('Use default (30%)'),
          matching: find.byType(TextButton),
        ),
      );
      expect(useDefaultButton.onPressed, isNull);

      // Changing Menu price incl. VAT updates Food cost (%) and re-enables
      // Use default (30%).
      await tester.enterText(menuFinder, '10.20');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(foodCostFinder).controller?.text, '20');
      await tester.tap(find.text('Use default (30%)'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(foodCostFinder).controller?.text, '30');
      expect(tester.widget<TextField>(menuFinder).controller?.text, '6.80');

      // Saving persists the €6.80 menu price on the recipe.
      await tester.ensureVisible(find.text('Save menu price'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save menu price'));
      await tester.pumpAndSettle();
      expect(find.text('Menu price updated.'), findsOneWidget);
      expect(find.text('€6.80'), findsWidgets);
    },
  );

  testWidgets(
    'converts density & weight/piece across purchases, recipes and stock (US-104)',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/ingredients');

      // Create Olive oil (volume, 0.91 g/ml).
      await tester.tap(find.text('New ingredient').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'Olive oil',
      );
      await tester.tap(find.byType(AppSelectField<Dimension>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Volume (ml / l)').last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Advanced options (waste %, category, unit conversions)'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Density (g/ml)'),
        '0,91',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Olive oil'), findsOneWidget);
      expect(find.text('0.91 g/ml'), findsOneWidget);

      // Create Eggs (count, 60 g/pc).
      await tester.tap(find.text('New ingredient').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'Eggs',
      );
      await tester.tap(find.byType(AppSelectField<Dimension>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Count (pc / dozen)').last);
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Advanced options (waste %, category, unit conversions)'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Weight per piece (g/pc)'),
        '60',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('60 g/pc'), findsOneWidget);

      // Purchase 1 l Olive oil (€9.10) and 30 pc Eggs (€7.50).
      // Unified Add item creates new slots at the top (no Create ingredient).
      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();
      expect(find.text('Create ingredient'), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
        'Olive oil',
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)').first,
        '9.10',
      );

      // Add item inserts a fresh highlighted empty slot at index 0 (top),
      // above Olive oil, and clears the highlight as soon as you type into it.
      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      final topPurchaseField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
      );
      expect(topPurchaseField.controller?.text, isEmpty);
      final emptyPurchaseCard = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(PurchaseLineEditorCard).first,
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (emptyPurchaseCard.decoration! as BoxDecoration).color,
        AppPalette.light.accentSoft,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
        'Eggs',
      );
      await tester.pumpAndSettle();
      final editedPurchaseCard = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(PurchaseLineEditorCard).first,
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (editedPurchaseCard.decoration! as BoxDecoration).color,
        AppPalette.light.surface,
      );
      // Pack size label shows the live unit (pc) and includes a ? help popup.
      final packHelp = find.bySemanticsLabel('Explain packs and pack size');
      expect(packHelp, findsWidgets);
      await tester.ensureVisible(packHelp.first);
      await tester.pumpAndSettle();
      await tester.tap(packHelp.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Packs × Pack size'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Pack size (pc)').first,
        '30',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)').first,
        '7.50',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Create recipe using grams for BOTH Olive oil (volume) and Eggs (count).
      await tester.tap(find.text('Recipes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New recipe').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Recipe name'),
        'Frittata',
      );
      // Line 1: 91 g Olive oil (= 100 ml -> €0.91).
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
        'Olive oil',
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity').first,
        '91',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'g'));
      await tester.pumpAndSettle();

      // Add ingredient inserts a fresh highlighted empty slot at the top
      // (index 0) and clears the highlight as soon as you type into it.
      await tester.tap(find.text('Add ingredient'));
      await tester.pumpAndSettle();
      final topRecipeField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
      );
      expect(topRecipeField.controller?.text, isEmpty);
      final emptyRecipeRow = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(RecipeLineEditorRow).first,
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (emptyRecipeRow.decoration! as BoxDecoration).color,
        AppPalette.light.accentSoft,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
        'Eggs',
      );
      await tester.pumpAndSettle();
      final editedRecipeRow = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(RecipeLineEditorRow).first,
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        (editedRecipeRow.decoration! as BoxDecoration).color,
        AppPalette.light.surfaceSubtle,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity').first,
        '120',
      );
      // Top line's Unit dropdown is now the first AppSelectField<Unit>.
      await tester.tap(find.byType(AppSelectField<Unit>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'g'));
      await tester.pumpAndSettle();

      // Default Q-factor is already 0% inside More options.
      await tester.ensureVisible(
        find.text('More options (Q-factor %, notes)'),
      );
      await tester.tap(
        find.text('More options (Q-factor %, notes)'),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(TextField, 'Q-factor % (blank = default 0%)'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Creating a recipe opens its detail view directly:
      // Total plate cost = €0.91 + €0.50 = €1.41; max portions = 10 (oil).
      expect(find.text('Frittata'), findsOneWidget);
      expect(find.text('€1.41'), findsWidgets);
      expect(find.textContaining('10 portions'), findsWidgets);
      expect(find.textContaining('91 g (= 100 ml)'), findsOneWidget);
      expect(find.textContaining('120 g (= 2 pc)'), findsOneWidget);
    },
  );

  testWidgets(
    'searches and filters ingredients by name, category and supplier (US-105)',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/ingredients');

      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();

      // Add a second ingredient from a different supplier to test the filter.
      await tester.tap(find.text('New ingredient').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'Basil',
      );
      await tester.tap(
        find.text('Advanced options (waste %, category, unit conversions)'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Category (optional)'),
        'Herbs',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Supplier / store (optional)'),
        'Farm Fresh',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)'),
        'Basil',
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)'),
        '4.00',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ingredients'));
      await tester.pumpAndSettle();
      expect(find.text('Bought from: Farm Fresh'), findsOneWidget);

      // Search by name substring.
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.hintText == 'Search by name, category or supplier…',
        ),
        'guan',
      );
      await tester.pumpAndSettle();
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.text('Spaghetti'), findsNothing);
      expect(find.text('Showing 1 of 5 ingredients'), findsOneWidget);

      // Clear search and filter by category.
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All categories'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Herbs'));
      await tester.pumpAndSettle();
      expect(find.text('Basil'), findsOneWidget);
      expect(find.text('Guanciale'), findsNothing);

      // Clear all filters, then filter by supplier.
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All suppliers'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Farm Fresh'));
      await tester.pumpAndSettle();
      expect(find.text('Basil'), findsOneWidget);
      expect(find.text('Spaghetti'), findsNothing);

      // Empty filter result shows reset button.
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.hintText == 'Search by name, category or supplier…',
        ),
        'truffle',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching ingredients'), findsOneWidget);
      await tester.tap(find.text('Clear filters').last);
      await tester.pumpAndSettle();
      expect(find.text('Spaghetti'), findsOneWidget);
      expect(find.text('Basil'), findsOneWidget);
    },
  );

  testWidgets(
    'calculates food cost directly in a recipe and auto-creates ingredients',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      // Zero ingredients, zero purchases — start directly from New recipe.
      await tester.tap(find.text('New recipe').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Recipe name'),
        'Pasta al Pomodoro',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Menu price incl. VAT (EUR, optional)'),
        '11.00',
      );

      // Type brand-new ingredient + inline price directly (no pantry setup!).
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)'),
        'Penne',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity'),
        '100',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR)'),
        '3.00',
      );
      await tester.pumpAndSettle();

      // Live preview computes exact €0.30 (with 0% default Q-factor).
      expect(find.text('Live food cost preview'), findsOneWidget);
      expect(find.text('€0.30'), findsWidgets);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Opens recipe detail directly with exact food cost & profit (no fake
      // 0-stock warning!).
      expect(find.text('Pasta al Pomodoro'), findsOneWidget);
      expect(find.text('€0.30'), findsWidgets);
      expect(find.text('Stock allows'), findsNothing);

      // Brand-new ingredient was auto-saved to Pantry with its direct price!
      await tester.tap(find.text('Ingredients'));
      await tester.pumpAndSettle();
      expect(find.text('Penne'), findsOneWidget);
      expect(find.textContaining('€3.00/kg'), findsOneWidget);
    },
  );

  testWidgets(
    'workflow guide graph renders wide multi-entry hub on desktop and jumps '
    'directly to tapped sections',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/guide');

      expect(find.text('AI draft'), findsOneWidget);
      expect(find.text('Recipes (Central hub)'), findsOneWidget);
      expect(find.text('Auto-saved ↔ live costs & yield'), findsOneWidget);
      expect(find.text('Plate cost ↔ menu price & target %'), findsOneWidget);
      expect(find.text('Two-way live sync'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(MermaidFlowchartView),
          matching: find.text('Ingredients'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No ingredients yet'), findsOneWidget);

      await tester.tap(find.text('How it works'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(MermaidFlowchartView),
          matching: find.text('Purchases'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No purchases recorded'), findsOneWidget);
    },
  );

  testWidgets(
    'workflow guide graph stacks cleanly on Italian phone at 1.4x font scale '
    'and navigates on tap',
    (tester) async {
      final harness = TestAppHarness(
        initialPreferences: const AppPreferences(
          locale: Locale('it'),
          textScaleFactor: 1.4,
        ),
      );
      await harness.pump(
        tester,
        initialLocation: '/guide',
        surfaceSize: const Size(390, 844),
      );

      expect(find.text('Bozza AI'), findsOneWidget);
      expect(find.text("Ricette (Cuore dell'app)"), findsOneWidget);
      expect(find.text('Salvataggio auto ↔ costi e resa'), findsOneWidget);
      expect(find.text('Sincronizzazione bidirezionale'), findsOneWidget);

      // Compact portrait rail indents branch cards (AI, Ingredients, Purchases,
      // Pricing, Stock) relative to the full-width central hub card so every
      // branch visibly connects into the shared tree spine.
      final hubLeft = tester
          .getTopLeft(
            find.ancestor(
              of: find.text("Ricette (Cuore dell'app)"),
              matching: find.byType(MermaidNodeCard),
            ),
          )
          .dx;
      final aiLeft = tester
          .getTopLeft(
            find.ancestor(
              of: find.text('Bozza AI'),
              matching: find.byType(MermaidNodeCard),
            ),
          )
          .dx;
      expect(aiLeft, greaterThan(hubLeft + 20));
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text("Ricette (Cuore dell'app)"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Ricette (Cuore dell'app)"));
      await tester.pumpAndSettle();
      expect(find.text('Nessuna ricetta'), findsOneWidget);
    },
  );

  testWidgets(
    'edits a single ingredient dose and price directly from Cost & scaling',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      // Tap Guanciale directly in the Cost & scaling breakdown.
      await tester.ensureVisible(find.text('Guanciale'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guanciale'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Edit ingredient & price'), findsOneWidget);
      // Pre-filled with Guanciale's dose (40 g), AP price (18.00 EUR/kg), yield 90%.
      expect(find.text('40 g × €20.00/kg usable = €0.80'), findsOneWidget);

      // Static "100% = no waste..." text lives inside the ? popup, not inline.
      expect(find.textContaining('100% = no waste'), findsNothing);
      final yieldHelp = find.bySemanticsLabel('Explain usable yield');
      expect(yieldHelp, findsOneWidget);
      await tester.ensureVisible(yieldHelp);
      await tester.pumpAndSettle();
      await tester.tap(yieldHelp);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('100% = no waste, 90% = 10% trim loss'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity'),
        '50',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR)'),
        '22.50',
      );
      await tester.pumpAndSettle();

      // Toggle usable yield from % to preselected unit (g): 90% of 50 g = 45 g.
      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<YieldInputMode>),
          matching: find.text('g'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('45 g usable out of 50 g (= 90%)'), findsOneWidget);

      // Entering more than the original 50 g quantity shows an inline error.
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable amount (g)'),
        '60',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Usable amount must be greater than 0 and at most 50 g.'),
        findsOneWidget,
      );

      // Restore 45 g usable out of 50 g (= 90%): 50 g × €25.00/kg = €1.25.
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable amount (g)'),
        '45',
      );
      await tester.pumpAndSettle();

      // Live preview and purchase-sync note appear immediately.
      expect(find.text('50 g × €25.00/kg usable = €1.25'), findsOneWidget);
      expect(
        find.textContaining('latest purchase cost'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Guanciale updates to €1.25 and Cost / plate recalculates to €2.50
      // ((1.98 - 0.80 + 1.25) * 1.03 = 2.5029 -> €2.50).
      expect(find.text('€1.25'), findsOneWidget);
      expect(find.text('€2.50'), findsWidgets);
    },
  );

  testWidgets(
    'shows VAT and Q-factor help popups on tap and hover in Settings',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/settings');

      final vatHelp = find.bySemanticsLabel('Explain VAT');
      final qFactorHelp = find.bySemanticsLabel('Explain Q-factor');
      expect(vatHelp, findsOneWidget);
      expect(qFactorHelp, findsOneWidget);

      // Tap opens VAT popup cleanly (mobile & desktop).
      await tester.ensureVisible(vatHelp);
      await tester.pumpAndSettle();
      await tester.tap(vatHelp);
      await tester.pumpAndSettle();
      expect(find.textContaining('VAT / Sales tax'), findsOneWidget);
      expect(
        find.textContaining('removes it before calculating net revenue'),
        findsOneWidget,
      );

      // Hover opens Q-factor popup cleanly on desktop too.
      await tester.ensureVisible(qFactorHelp);
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(qFactorHelp));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Q-factor (seasoning buffer)'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Set to 0% if you weigh everything directly.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'edits recipe name, Q-factor, base portions, ingredients, and notes '
    'directly in place without a top Edit button',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      // AppBar has no top Edit action (only Delete); title itself is editable.
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Edit'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byTooltip('Delete'),
        ),
        findsOneWidget,
      );

      // 1. Rename recipe inline in the AppBar.
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(TextField),
        ),
        'Roman Carbonara',
      );
      await tester.tap(find.byIcon(Icons.check_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Roman Carbonara'), findsOneWidget);

      // 2. Reset per-recipe 3% Q-factor to workspace default (0%) inline.
      await tester.tap(find.textContaining('Q-factor (3%').first);
      await tester.pumpAndSettle();
      final qCardRect = tester.getRect(find.byType(RecipeQFactorInlineEditor));
      final qCancelRect = tester.getRect(find.text('Cancel'));
      final qDefaultRect = tester.getRect(find.text('Use default (0%)'));
      final qSaveRect = tester.getRect(find.text('Save'));
      expect(qCancelRect.center.dx, lessThan(qCardRect.center.dx));
      expect(qDefaultRect.center.dx, greaterThan(qCardRect.center.dx));
      expect(qSaveRect.center.dx, greaterThan(qDefaultRect.center.dx));
      await tester.tap(find.text('Use default (0%)'));
      await tester.pumpAndSettle();
      expect(find.text('€1.98'), findsWidgets);

      // 3. Base vs. target portions help popup explains both roles on tap.
      final scalingHelp = find.bySemanticsLabel(
        'Explain base and target portions',
      );
      expect(scalingHelp, findsOneWidget);
      await tester.ensureVisible(scalingHelp);
      await tester.pumpAndSettle();
      await tester.tap(scalingHelp);
      await tester.pumpAndSettle();
      expect(find.textContaining('Base vs. target portions'), findsOneWidget);
      expect(
        find.textContaining('without changing your saved recipe.'),
        findsOneWidget,
      );

      // Edit base recipe portions inline (1 -> 2 halves Cost / plate).
      await tester.ensureVisible(find.text('Base recipe: 1 portion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Base recipe: 1 portion'));
      await tester.pumpAndSettle();
      // 2-button editors keep both Cancel and Save grouped on the right.
      final portionsCardRect = tester.getRect(
        find.byType(RecipeBasePortionsInlineEditor),
      );
      final portionsCancelRect = tester.getRect(find.text('Cancel'));
      final portionsSaveRect = tester.getRect(find.text('Save'));
      expect(
        portionsCancelRect.center.dx,
        greaterThan(portionsCardRect.center.dx),
      );
      expect(
        portionsSaveRect.center.dx,
        greaterThan(portionsCancelRect.center.dx),
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Portions yielded'),
        '2',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Base recipe: 2 portions'), findsOneWidget);
      expect(find.text('€0.99'), findsWidgets);

      // 4. Add a brand-new ingredient right inside Cost & scaling.
      await tester.ensureVisible(find.text('Add ingredient'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add ingredient'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)'),
        'Black pepper',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity'),
        '5',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR)'),
        '40.00',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Black pepper'), findsOneWidget);

      // 5. Tap Black pepper and remove it right from its inline editor.
      await tester.ensureVisible(find.text('Black pepper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Black pepper'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Remove'));
      await tester.pumpAndSettle();
      final lineCardRect = tester.getRect(find.byType(CostingLineInlineEditor));
      final lineCancelRect = tester.getRect(find.text('Cancel'));
      final lineRemoveRect = tester.getRect(find.text('Remove'));
      final lineSaveRect = tester.getRect(find.text('Save'));
      expect(lineCancelRect.center.dx, lessThan(lineCardRect.center.dx));
      expect(lineRemoveRect.center.dx, greaterThan(lineCardRect.center.dx));
      expect(lineSaveRect.center.dx, greaterThan(lineRemoveRect.center.dx));
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Black pepper'), findsNothing);

      // 6. Edit kitchen notes inline at the bottom of Cost & scaling.
      await tester.scrollUntilVisible(
        find.descendant(
          of: find.byType(RecipeNotesCard),
          matching: find.text('Edit'),
        ),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      final notesCardRect = tester.getRect(find.byType(RecipeNotesCard));
      final notesTextRect = tester.getRect(
        find.textContaining('Worked example'),
      );
      final notesEditRect = tester.getRect(
        find.descendant(
          of: find.byType(RecipeNotesCard),
          matching: find.text('Edit'),
        ),
      );
      expect(notesEditRect.top, greaterThanOrEqualTo(notesTextRect.bottom));
      expect(notesEditRect.center.dx, greaterThan(notesCardRect.center.dx));
      await tester.tap(
        find.descendant(
          of: find.byType(RecipeNotesCard),
          matching: find.text('Edit'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes (optional)'),
        'Serve immediately',
      );
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Serve immediately'), findsOneWidget);
    },
  );

  testWidgets(
    'supports pack-size pricing (e.g. €3 for 250 ml Panna) across Recipes '
    'and Ingredients without mental unit conversion',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      // 1. Create a recipe with Panna: 250 ml priced at €3 for 250 ml -> €3.00.
      await tester.tap(find.text('New recipe').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Recipe name'),
        'Panna cotta',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient (pick or type new)').first,
        'Panna',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Quantity').first,
        '250',
      );
      // Select ml for Quantity unit (first AppSelectField<Unit>).
      await tester.tap(find.byType(AppSelectField<Unit>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'ml'));
      await tester.pumpAndSettle();

      // Enter Price = 3, For = 250, Unit = ml (second AppSelectField<Unit>).
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR)').first,
        '3',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'For').first,
        '250',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'ml'));
      await tester.pumpAndSettle();

      // Live preview immediately calculates €3.00 (not €0.75!).
      expect(find.text('€3.00'), findsWidgets);

      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Recipe detail shows exact €3.00 plate cost and €12.00/l usable cost.
      expect(find.text('Panna cotta'), findsOneWidget);
      expect(find.text('€3.00'), findsWidgets);
      expect(find.textContaining('€12.00/l'), findsOneWidget);

      // 2. Edit Panna inline in Cost & scaling: €4 for 500 ml -> €8.00/l -> €2.00.
      await tester.ensureVisible(find.text('Panna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Panna'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR)'),
        '4',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'For'),
        '500',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'ml'));
      await tester.pumpAndSettle();
      expect(find.text('250 ml × €8.00/l usable = €2.00'), findsOneWidget);
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('€2.00'), findsWidgets);

      // 3. Create Butter in Ingredients priced at €2.80 for 250 g -> €11.20/kg.
      await tester.tap(find.text('Ingredients'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New ingredient').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'Butter',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Price (EUR, optional)'),
        '2.80',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'For'),
        '250',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'g'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Butter'), findsOneWidget);
      expect(find.textContaining('€11.20/kg'), findsOneWidget);
    },
  );
}
