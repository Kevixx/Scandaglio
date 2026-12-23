import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

void main() {
  group('Money', () {
    test('adds and subtracts without floating-point drift', () {
      final a = Money.parse('0.10', 'EUR');
      final b = Money.parse('0.20', 'EUR');

      expect(a + b, equals(Money.parse('0.30', 'EUR')));
      expect(b - a, equals(Money.parse('0.10', 'EUR')));
    });

    test('multiplies, divides, ratios and compares exact decimals', () {
      final price = Money.parse('10.00', 'EUR');
      expect(price * Decimal.parse('1.5'), equals(Money.parse('15.00', 'EUR')));
      expect(price.dividedBy(Decimal.fromInt(4)), Money.parse('2.50', 'EUR'));
      expect(Money.parse('2.50', 'EUR').ratioTo(price), Decimal.parse('0.25'));
      expect(Money.parse('1', 'EUR').compareTo(price), lessThan(0));
      expect(Money.zero('EUR').isZero, isTrue);
      expect(Money.parse('-1', 'EUR').isNegative, isTrue);
      expect(price.isPositive, isTrue);
      expect(price.toString(), '10 EUR');
      expect(price.hashCode, Money.parse('10.00', 'EUR').hashCode);
    });

    test('rounds at .005 boundary away from zero for display', () {
      expect(
        Money.parse('2.005', 'EUR').rounded(),
        equals(Money.parse('2.01', 'EUR')),
      );
      expect(
        Money.parse('2.004', 'EUR').rounded(),
        equals(Money.parse('2.00', 'EUR')),
      );
      expect(
        Money.parse('2.0394', 'EUR').rounded(),
        equals(Money.parse('2.04', 'EUR')),
      );
    });

    test('handles very large and very small decimals', () {
      final huge = Money.parse('999999999999.99', 'EUR');
      final tiny = Money.parse('0.0000001', 'EUR');
      expect(huge + tiny, equals(Money.parse('999999999999.9900001', 'EUR')));
    });

    test('throws on currency mismatch or zero division', () {
      final eur = Money.parse('1', 'EUR');
      final usd = Money.parse('1', 'USD');

      expect(() => eur + usd, throwsArgumentError);
      expect(() => eur - usd, throwsArgumentError);
      expect(() => eur.ratioTo(usd), throwsArgumentError);
      expect(() => eur.compareTo(usd), throwsArgumentError);
      expect(() => eur.dividedBy(Decimal.zero), throwsArgumentError);
    });
  });

  group('Quantity, Unit and Dimension', () {
    test('converts between compatible units accurately', () {
      final kg = Quantity.parse('1.5', Unit.kilogram);
      expect(
        kg.convertTo(Unit.gram),
        equals(Quantity.parse('1500', Unit.gram)),
      );
      expect(kg, equals(Quantity.parse('1500', Unit.gram)));
      expect(kg.hashCode, Quantity.parse('1500', Unit.gram).hashCode);

      final litres = Quantity.parse('2', Unit.litre);
      expect(
        litres.convertTo(Unit.decilitre),
        equals(Quantity.parse('20', Unit.decilitre)),
      );
      expect(
        litres.convertTo(Unit.centilitre),
        equals(Quantity.parse('200', Unit.centilitre)),
      );
      expect(
        litres.convertTo(Unit.millilitre),
        equals(Quantity.parse('2000', Unit.millilitre)),
      );

      final dozen = Quantity.parse('2.5', Unit.dozen);
      expect(
        dozen.convertTo(Unit.piece),
        equals(Quantity.parse('30', Unit.piece)),
      );
    });

    test('combines quantities in different units of the same dimension', () {
      final sum =
          Quantity.parse('1', Unit.kilogram) + Quantity.parse('250', Unit.gram);
      expect(sum, equals(Quantity.parse('1250', Unit.gram)));
      expect(
        sum - Quantity.parse('0.5', Unit.kilogram),
        Quantity.parse('750', Unit.gram),
      );
      expect(
        Quantity.parse(
          '1',
          Unit.kilogram,
        ).ratioTo(Quantity.parse('250', Unit.gram)),
        Decimal.fromInt(4),
      );
      expect(
        Quantity.parse(
          '500',
          Unit.gram,
        ).compareTo(Quantity.parse('1', Unit.kilogram)),
        lessThan(0),
      );
      expect(Quantity.zero(Dimension.mass).isZero, isTrue);
      expect(Quantity.parse('2', Unit.gram).isPositive, isTrue);
      expect(Quantity.parse('2', Unit.gram).toString(), '2 g');
    });

    test('rejects cross-dimension conversion and arithmetic', () {
      final grams = Quantity.parse('100', Unit.gram);
      final ml = Quantity.parse('100', Unit.millilitre);

      expect(grams.canConvertTo(Unit.kilogram), isTrue);
      expect(grams.canConvertTo(Unit.millilitre), isFalse);
      expect(() => grams.convertTo(Unit.millilitre), throwsArgumentError);
      expect(() => grams + ml, throwsArgumentError);
      expect(() => grams - ml, throwsArgumentError);
      expect(() => grams.ratioTo(ml), throwsArgumentError);
      expect(() => grams.compareTo(ml), throwsArgumentError);
    });

    test('parses unit codes and dimension names', () {
      expect(Unit.tryParse('kg'), Unit.kilogram);
      expect(Unit.tryParse('dz'), Unit.dozen);
      expect(Unit.tryParse('unknown'), isNull);

      expect(Dimension.tryParse('mass'), Dimension.mass);
      expect(Dimension.tryParse('volume'), Dimension.volume);
      expect(Dimension.tryParse('count'), Dimension.count);
      expect(Dimension.tryParse('unknown'), isNull);
      expect(Dimension.mass.units, [Unit.gram, Unit.kilogram]);
      expect(Dimension.volume.baseUnit, Unit.millilitre);
      expect(Dimension.count.baseUnit, Unit.piece);
    });
  });

  group('Percentage', () {
    test('converts between percent and fraction and computes complement', () {
      final fc = Percentage.parsePercent('28');
      expect(fc.fraction, Decimal.parse('0.28'));
      expect(fc.percent, Decimal.fromInt(28));
      expect(fc.complement, Percentage.parsePercent('72'));
      expect(fc.isPositive, isTrue);
      expect(fc.isNegative, isFalse);
      expect(fc.isWithinZeroExclusiveToHundred, isTrue);
      expect(fc.compareTo(Percentage.hundred), lessThan(0));
      expect(
        fc.hashCode,
        Percentage.fromFraction(Decimal.parse('0.28')).hashCode,
      );
      expect(fc.toString(), '28%');
    });

    test('validates zero and 100 % boundaries for yield', () {
      expect(Percentage.zero.isWithinZeroExclusiveToHundred, isFalse);
      expect(Percentage.hundred.isWithinZeroExclusiveToHundred, isTrue);
      expect(
        Percentage.parsePercent('100.1').isWithinZeroExclusiveToHundred,
        isFalse,
      );
      expect(Percentage.parsePercent('-1').isNegative, isTrue);
    });
  });

  group('Result and SystemClock', () {
    test('exposes value and failure helpers', () {
      const Result<int> ok = Ok(42);
      const Result<int> err = Err(NotFoundFailure('x'));

      expect(ok.isOk, isTrue);
      expect(ok.valueOrNull, 42);
      expect(ok.failureOrNull, isNull);

      expect(err.isOk, isFalse);
      expect(err.valueOrNull, isNull);
      expect(err.failureOrNull, isA<NotFoundFailure>());
    });

    test('SystemClock returns UTC time', () {
      expect(const SystemClock().nowUtc().isUtc, isTrue);
    });
  });
}
