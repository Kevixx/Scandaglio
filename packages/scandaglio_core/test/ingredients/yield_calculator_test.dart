import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

void main() {
  const calculator = YieldCalculator();

  group('YieldCalculator', () {
    test('computes exact yield percentage from usable amount <= reference', () {
      final result = calculator.percentageFromUsableAmount(
        usableAmount: Decimal.parse('90'),
        referenceAmount: Decimal.parse('100'),
      );
      expect(result.valueOrNull, Percentage.parsePercent('90'));

      final full = calculator.percentageFromUsableAmount(
        usableAmount: Decimal.parse('40'),
        referenceAmount: Decimal.parse('40'),
      );
      expect(full.valueOrNull, Percentage.hundred);

      final decimalRatio = calculator.percentageFromUsableAmount(
        usableAmount: Decimal.parse('36'),
        referenceAmount: Decimal.parse('40'),
      );
      expect(decimalRatio.valueOrNull, Percentage.parsePercent('90'));
    });

    test('handles repeating fractions without floating-point crash', () {
      final result = calculator.percentageFromUsableAmount(
        usableAmount: Decimal.one,
        referenceAmount: Decimal.fromInt(3),
      );
      expect(result.isOk, isTrue);
      expect(
        result.valueOrNull!.percent.round(scale: 1),
        Decimal.parse('33.3'),
      );
    });

    test(
      'rejects usable amount greater than reference or non-positive inputs',
      () {
        final cases = [
          (Decimal.parse('105'), Decimal.parse('100')),
          (Decimal.zero, Decimal.parse('100')),
          (Decimal.parse('-5'), Decimal.parse('100')),
          (Decimal.parse('50'), Decimal.zero),
          (Decimal.parse('50'), Decimal.parse('-100')),
        ];
        for (final (usable, ref) in cases) {
          final result = calculator.percentageFromUsableAmount(
            usableAmount: usable,
            referenceAmount: ref,
          );
          expect(
            result.failureOrNull,
            const ValidationFailure([ValidationCode.percentageOutOfRange]),
          );
        }
      },
    );

    test('computes usable amount from reference quantity and yield rate', () {
      expect(
        calculator.usableAmountOf(
          referenceAmount: Decimal.parse('40'),
          yieldRate: Percentage.parsePercent('90'),
        ),
        Decimal.parse('36'),
      );
      expect(
        calculator.usableAmountOf(
          referenceAmount: Decimal.parse('1000'),
          yieldRate: Percentage.parsePercent('85.5'),
        ),
        Decimal.parse('855'),
      );
    });

    test('picks natural smaller base unit reference for price units', () {
      expect(
        calculator.referenceForUnit(Unit.kilogram),
        (unit: Unit.gram, referenceAmount: Decimal.fromInt(1000)),
      );
      expect(
        calculator.referenceForUnit(Unit.litre),
        (unit: Unit.millilitre, referenceAmount: Decimal.fromInt(1000)),
      );
      expect(
        calculator.referenceForUnit(Unit.dozen),
        (unit: Unit.piece, referenceAmount: Decimal.fromInt(12)),
      );
      expect(
        calculator.referenceForUnit(Unit.gram),
        (unit: Unit.gram, referenceAmount: Decimal.one),
      );
      expect(
        calculator.referenceForUnit(Unit.piece),
        (unit: Unit.piece, referenceAmount: Decimal.one),
      );
    });
  });
}
