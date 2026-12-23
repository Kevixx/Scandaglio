import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

void main() {
  group('DecimalInputParser', () {
    const parser = DecimalInputParser();

    test('parses dot, comma, mixed grouping and whitespace', () {
      expect(parser.tryParse('12.50'), Decimal.parse('12.50'));
      expect(parser.tryParse('12,50'), Decimal.parse('12.50'));
      expect(parser.tryParse('1.234,56'), Decimal.parse('1234.56'));
      expect(parser.tryParse('1,234.56'), Decimal.parse('1234.56'));
      expect(parser.tryParse(' 42 '), Decimal.fromInt(42));
      expect(parser.tryParse(''), isNull);
      expect(parser.tryParse('abc'), isNull);
    });
  });

  group('Locale formatters', () {
    test('MoneyFormatter formats currency and scales unit costs', () {
      const fmt = MoneyFormatter('en_US');
      expect(fmt.format(Money.parse('2.0394', 'EUR')), '€2.04');
      expect(fmt.formatEditable(Decimal.parse('2.0394')), '2.04');

      final perKg = fmt.formatUnitCost(
        Money.parse('0.02', 'EUR'),
        Dimension.mass,
      );
      expect(perKg.displayUnit, Unit.kilogram);
      expect(perKg.price, '€20.00');

      final perLitre = fmt.formatUnitCost(
        Money.parse('0.002', 'EUR'),
        Dimension.volume,
      );
      expect(perLitre.displayUnit, Unit.litre);
      expect(perLitre.price, '€2.00');

      final perPiece = fmt.formatUnitCost(
        Money.parse('0.25', 'EUR'),
        Dimension.count,
      );
      expect(perPiece.displayUnit, Unit.piece);
      expect(perPiece.price, '€0.25');
    });

    test('PercentageFormatter and DateFormatter format cleanly', () {
      const pct = PercentageFormatter('en_US');
      expect(pct.format(Percentage.parsePercent('18.7')), '18.7%');
      expect(pct.formatCompact(Percentage.parsePercent('10')), '10%');
      expect(pct.formatCompact(Percentage.parsePercent('10.5')), '10.5%');
      expect(pct.formatEditable(Percentage.parsePercent('10.0')), '10');
      expect(pct.formatEditable(Percentage.parsePercent('10.25')), '10.25');

      const dateFmt = DateFormatter('en_US');
      expect(dateFmt.formatDate(DateTime.utc(2026, 12, 22)), contains('2026'));
    });

    testWidgets('QuantityFormatter & DomainLocalizer localize all codes', (
      tester,
    ) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context)!; // Installed above.
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final qty = QuantityFormatter('en_US', l10n);
      expect(qty.format(Quantity.parse('100', Unit.gram)), '100 g');
      expect(qty.formatFriendly(Quantity.parse('1500', Unit.gram)), '1.5 kg');
      expect(
        qty.formatFriendly(Quantity.parse('2000', Unit.millilitre)),
        '2 l',
      );
      expect(qty.formatFriendly(Quantity.parse('500', Unit.gram)), '500 g');
      expect(qty.formatEditable(Decimal.parse('2.0')), '2');
      expect(qty.formatEditable(Decimal.parse('2.5')), '2.5');

      final localizer = DomainLocalizer(l10n);
      for (final dim in Dimension.values) {
        expect(localizer.dimension(dim), isNotEmpty);
      }
      for (final unit in Unit.values) {
        expect(localizer.unit(unit), isNotEmpty);
      }
      for (final method in CostingMethod.values) {
        expect(localizer.costingMethod(method), isNotEmpty);
      }
      for (final code in ValidationCode.values) {
        expect(localizer.validationCode(code), isNotEmpty);
      }
      expect(
        localizer.failureMessages(const NotFoundFailure('x')),
        [l10n.validationNotFound],
      );
      expect(
        localizer.failureMessages(
          const IngredientInUseFailure(
            recipeNames: ['Carbonara'],
            purchaseCount: 0,
          ),
        ),
        [contains('Carbonara')],
      );
      expect(
        localizer.failureMessages(
          const IngredientInUseFailure(recipeNames: [], purchaseCount: 2),
        ),
        [contains('2 purchases')],
      );
      expect(
        localizer.failureMessages(
          const IngredientInUseFailure(
            recipeNames: ['Carbonara'],
            purchaseCount: 1,
          ),
        ),
        [contains('Carbonara')],
      );
      expect(localizer.portions(Decimal.one, 'en_US'), '1 portion');
      expect(localizer.portions(Decimal.fromInt(4), 'en_US'), '4 portions');
      expect(localizer.portions(Decimal.parse('2.5'), 'en_US'), '2.5 portions');
    });
  });
}
