import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/desktop_sidebar.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_view.dart';
import 'package:scandaglio_app/features/guide/presentation/price_breakdown_chart.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/formula_caption.dart';
import 'package:scandaglio_app/shared/widgets/language_flag.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets(
    'loads Carbonara sample and verifies costing, pricing, formulas, stock',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      // Desktop breakpoint shows our custom DesktopSidebar.
      expect(find.byType(DesktopSidebar), findsOneWidget);
      expect(find.text('No recipes yet'), findsOneWidget);

      // Seed the worked example from DOMAIN.md.
      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();

      expect(find.text('Spaghetti alla carbonara'), findsOneWidget);
      expect(find.text('€2.04'), findsOneWidget);
      expect(find.text('€8.87'), findsOneWidget);
      expect(find.textContaining('18.7%'), findsOneWidget);
      expect(find.textContaining('10 portions'), findsOneWidget);
      expect(find.textContaining('Margin'), findsNothing);

      // Open Recipe Detail -> Hero bar + Cost & scaling tab.
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      expect(find.text('Top cost'), findsOneWidget);
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.byType(FormulaCaption), findsOneWidget);

      // Scale to 10 portions.
      await tester.tap(find.widgetWithText(ChoiceChip, '10 portions'));
      await tester.pumpAndSettle();
      expect(find.text('€20.39'), findsWidgets);

      // Switch to Pricing & profit tab.
      await tester.tap(find.text('Pricing & profit'));
      await tester.pumpAndSettle();

      expect(find.text('Add % on cost'), findsOneWidget);
      expect(find.text('€10.91'), findsOneWidget);
      expect(find.text('€8.87'), findsWidgets);
      expect(find.text('434.9%'), findsOneWidget);
      expect(find.textContaining('Margin'), findsNothing);
      expect(find.byType(FormulaCaption), findsNWidgets(2));

      // Switch suggester to Target food cost % and enter 28%.
      await tester.tap(find.text('Target food cost %'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Target food cost % of net price (e.g. 28)',
        ),
        '28',
      );
      await tester.pumpAndSettle();
      expect(find.text('€7.28'), findsOneWidget);
      expect(find.text('€8.01'), findsOneWidget);

      // Apply suggested price as menu price.
      await tester.ensureVisible(find.text('Use as menu price'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use as menu price'));
      await tester.pumpAndSettle();
      expect(find.text('Menu price updated.'), findsOneWidget);

      // Switch to Stock & leftovers tab.
      await tester.tap(find.text('Stock & leftovers'));
      await tester.pumpAndSettle();

      expect(find.text('10 portions'), findsWidgets);
      expect(find.text('Runs out first'), findsWidgets);
      expect(find.text('500 g'), findsWidgets);
      expect(find.byType(FormulaCaption), findsOneWidget);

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

    // Open Italian Guide screen and verify Mermaid (.mmd) diagram + chart.
    await tester.tap(find.text('Come funziona').first);
    await tester.pumpAndSettle();
    expect(find.text('Come funziona Scandaglio'), findsOneWidget);
    expect(find.byType(MermaidFlowchartView), findsOneWidget);
    expect(find.text('Prezzi pagati e quantità acquistate'), findsOneWidget);
    expect(find.byType(PriceBreakdownChart), findsOneWidget);

    // Toggle raw .mmd source view cleanly.
    await tester.tap(find.text('Mostra .mmd'));
    await tester.pumpAndSettle();
    expect(find.textContaining('flowchart TD'), findsOneWidget);
    await tester.tap(find.text('Nascondi .mmd'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text("Formule usate nell'app"),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text("Formule usate nell'app"), findsOneWidget);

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
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable yield (%)'),
        '85,5',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Tomatoes'), findsOneWidget);
      expect(find.text('Yield 85.5%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'San Marzano Tomatoes',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('San Marzano Tomatoes'), findsOneWidget);

      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Supplier / store (optional)'),
        'Mercato',
      );
      await tester.tap(find.byType(AppSelectField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('San Marzano Tomatoes').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Packs'), '2');
      await tester.enterText(
        find.widgetWithText(TextField, 'Pack size'),
        '2.5',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)'),
        '15,00',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('5 kg'), findsOneWidget);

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
    await tester.tap(find.byType(AppSelectField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spaghetti').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Usable quantity'),
      '400',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Cacio e pepe'), findsOneWidget);
    expect(find.text('€0.25'), findsWidgets);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Restaurant / workspace name'),
      'Trattoria da Marco',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Default VAT / IVA (%)'),
      '10',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Workspace settings saved.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Currency (ISO code, e.g. EUR)'),
      'EURO',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a 3-letter ISO currency code (e.g. EUR).'),
      findsOneWidget,
    );
  });

  testWidgets('adapts navigation to bottom NavigationBar on phone width', (
    tester,
  ) async {
    final harness = TestAppHarness();
    await harness.pump(tester, surfaceSize: const Size(390, 844));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
    expect(AppLocalizations.supportedLocales, contains(const Locale('it')));
  });

  testWidgets('adjusts and resets per-recipe target food cost % (US-409)', (
    tester,
  ) async {
    final harness = TestAppHarness();
    await harness.pump(tester);

    await tester.tap(find.text('Load Carbonara sample'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Spaghetti alla carbonara'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pricing & profit'));
    await tester.pumpAndSettle();

    expect(find.text('Default: 30%'), findsOneWidget);
    expect(find.text('Within your 30% food cost target.'), findsOneWidget);

    // Rejects invalid percentage cleanly.
    await tester.enterText(
      find.widgetWithText(TextField, 'Recipe target food cost (%)'),
      '105',
    );
    await tester.tap(find.text('Save target'));
    await tester.pumpAndSettle();
    expect(
      find.text('Percentage is outside the allowed range.'),
      findsOneWidget,
    );

    // Save custom 15% target (< Carbonara's 18.7% -> flags above target).
    await tester.enterText(
      find.widgetWithText(TextField, 'Recipe target food cost (%)'),
      '15',
    );
    await tester.tap(find.text('Save target'));
    await tester.pumpAndSettle();

    expect(find.text('Recipe target food cost updated.'), findsOneWidget);
    expect(find.text('Custom: 15%'), findsOneWidget);
    expect(find.text('Above your 15% food cost target.'), findsOneWidget);

    // Price suggester defaults to this recipe's 15% target in food cost mode.
    await tester.tap(find.text('Target food cost %'));
    await tester.pumpAndSettle();
    final suggesterField = tester.widget<TextField>(
      find.widgetWithText(
        TextField,
        'Target food cost % of net price (e.g. 28)',
      ),
    );
    expect(suggesterField.controller?.text, '15');

    // Back to Recipes list shows the custom Target 15% badge.
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    expect(find.text('Target 15%'), findsOneWidget);

    // Re-open and reset back to workspace default (30%).
    await tester.tap(find.text('Spaghetti alla carbonara'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pricing & profit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use default (30%)'));
    await tester.pumpAndSettle();
    expect(find.text('Default: 30%'), findsOneWidget);
    expect(find.text('Within your 30% food cost target.'), findsOneWidget);
  });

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
      await tester.enterText(
        find.widgetWithText(TextField, 'Average weight per piece (g/pc)'),
        '60',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('60 g/pc'), findsOneWidget);

      // Purchase 1 l Olive oil (€9.10) and 30 pc Eggs (€7.50).
      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppSelectField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Olive oil').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)').first,
        '9.10',
      );

      await tester.tap(find.text('Add item'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppSelectField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eggs').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Pack size').last,
        '30',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Line total (EUR)').last,
        '7.50',
      );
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
      await tester.enterText(
        find.widgetWithText(TextField, 'Q-factor % (blank = default 3%)'),
        '0',
      );
      // Line 1: 91 g Olive oil (= 100 ml -> €0.91).
      await tester.tap(find.byType(AppSelectField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Olive oil').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable quantity').first,
        '91',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('g').last);
      await tester.pumpAndSettle();

      // Line 2: 120 g Eggs (= 2 pc -> €0.50).
      await tester.tap(find.text('Add ingredient'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppSelectField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eggs').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Usable quantity').last,
        '120',
      );
      await tester.tap(find.byType(AppSelectField<Unit>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('g').last);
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
      await tester.tap(find.byType(AppSelectField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Basil').last);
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
}
