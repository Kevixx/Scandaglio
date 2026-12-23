import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets(
    'loads Carbonara sample and verifies costing, pricing, formulas, stock',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester);

      // Desktop breakpoint shows NavigationRail.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('No recipes yet'), findsOneWidget);

      // Seed the worked example from DOMAIN.md.
      await tester.tap(find.text('Load Carbonara sample'));
      await tester.pumpAndSettle();

      expect(find.text('Spaghetti alla carbonara'), findsOneWidget);
      expect(find.text('€2.04'), findsOneWidget);
      expect(find.text('€8.87'), findsOneWidget); // Profit / plate
      expect(find.text('18.7%'), findsOneWidget);
      expect(find.text('10 portions'), findsOneWidget);
      // No "margin" jargon anywhere in the UI.
      expect(find.textContaining('Margin'), findsNothing);

      // Open Recipe Detail -> Cost & scaling tab.
      await tester.tap(find.text('Spaghetti alla carbonara'));
      await tester.pumpAndSettle();

      expect(find.text('Top cost'), findsOneWidget);
      expect(find.text('Guanciale'), findsOneWidget);
      expect(find.textContaining('Formula:'), findsOneWidget);

      // Scale to 10 portions.
      await tester.tap(find.widgetWithText(ChoiceChip, '10 portions'));
      await tester.pumpAndSettle();
      expect(find.text('€20.39'), findsWidgets);

      // Switch to Pricing & profit tab.
      await tester.tap(find.text('Pricing & profit'));
      await tester.pumpAndSettle();

      expect(find.text('Add % on cost'), findsOneWidget);
      expect(find.text('€10.91'), findsOneWidget);
      expect(find.text('€8.87'), findsOneWidget);
      expect(find.text('434.9%'), findsOneWidget);
      expect(find.textContaining('Margin'), findsNothing);
      expect(find.textContaining('Formula:'), findsNWidgets(2));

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
      await tester.tap(find.text('Use as menu price'));
      await tester.pumpAndSettle();
      expect(find.text('Menu price updated.'), findsOneWidget);

      // Switch to Stock & leftovers tab.
      await tester.tap(find.text('Stock & leftovers'));
      await tester.pumpAndSettle();

      expect(find.text('10 portions'), findsOneWidget);
      expect(find.text('Runs out first'), findsWidgets);
      expect(find.text('500 g'), findsWidgets); // Guanciale leftover EP.
      expect(find.textContaining('Formula:'), findsOneWidget);

      // Plan 12 portions -> shows shortage on Spaghetti.
      await tester.enterText(
        find.widgetWithText(TextField, 'Portions to make'),
        '12',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Short by'), findsOneWidget);
    },
  );

  testWidgets(
    'creates, edits, blocks in-use delete, and deletes unused items',
    (tester) async {
      final harness = TestAppHarness();
      await harness.pump(tester, initialLocation: '/ingredients');

      // Create ingredient with comma decimal yield.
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

      // Edit ingredient.
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Ingredient name'),
        'San Marzano Tomatoes',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('San Marzano Tomatoes'), findsOneWidget);

      // Navigate to Purchases and create a pack-priced purchase.
      await tester.tap(find.text('Purchases'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New purchase').first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Supplier / store (optional)'),
        'Mercato',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>));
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

      // Ingredient still used in purchase -> delete shows clear explanation.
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

      // Delete the purchase first, then delete the ingredient cleanly.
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

  testWidgets('opens How it works guide from banner and navigation', (
    tester,
  ) async {
    final harness = TestAppHarness();
    await harness.pump(tester);

    await tester.tap(find.text('Load Carbonara sample'));
    await tester.pumpAndSettle();

    // Tap the inline banner's "How it works" link.
    await tester.tap(find.widgetWithText(TextButton, 'How it works'));
    await tester.pumpAndSettle();

    expect(find.text('How Scandaglio works'), findsOneWidget);
    expect(find.text('How the 3 sections fit together'), findsOneWidget);
    expect(find.text('Formulas used everywhere'), findsOneWidget);
  });

  testWidgets('creates a multi-portion recipe and updates workspace settings', (
    tester,
  ) async {
    final harness = TestAppHarness();
    await harness.pump(tester, initialLocation: '/ingredients');

    await tester.tap(find.text('Load Carbonara sample'));
    await tester.pumpAndSettle();

    // Create a new 4-portion recipe via dialog.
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
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spaghetti').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Usable quantity'),
      '400',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Lands on detail screen for the newly created recipe.
    expect(find.text('Cacio e pepe'), findsOneWidget);
    expect(find.text('€0.25'), findsWidgets);

    // Update Settings.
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

    // Invalid currency surfaces localized validation banner.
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
    expect(find.byType(NavigationRail), findsNothing);
    expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
  });
}
