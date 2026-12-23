import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Formats [Money] values according to the active locale and currency
/// (US-704). Rounding happens here, at display time only.
final class MoneyFormatter {
  const MoneyFormatter(this.localeName);

  final String localeName;

  /// Formats [money] rounded to [decimalDigits] (default 2).
  String format(Money money, {int decimalDigits = 2}) {
    final rounded = money.rounded(decimalDigits);
    final formatter = NumberFormat.simpleCurrency(
      locale: localeName,
      name: rounded.currency,
      decimalDigits: decimalDigits,
    );
    return formatter.format(_toDisplayNumber(rounded.amount, decimalDigits));
  }

  /// Formats a base-unit cost (per `g`, `ml`, or `pc`) scaled to a chef-
  /// friendly reference unit (`kg` for mass, `l` for volume, `pc` for count).
  ({String price, Unit displayUnit}) formatUnitCost(
    Money costPerBaseUnit,
    Dimension dimension,
  ) {
    final displayUnit = switch (dimension) {
      Dimension.mass => Unit.kilogram,
      Dimension.volume => Unit.litre,
      Dimension.count => Unit.piece,
    };
    final scaled = costPerBaseUnit * displayUnit.factorToBase;
    return (price: format(scaled), displayUnit: displayUnit);
  }

  /// Formats a plain [Decimal] for text input fields without grouping
  /// separators so users can edit cleanly.
  String formatEditable(Decimal value, {int maxFractionDigits = 2}) {
    final rounded = value.round(scale: maxFractionDigits);
    return rounded.toString();
  }

  double _toDisplayNumber(Decimal rounded, int decimalDigits) {
    // Only invoked after exact Decimal rounding for intl's NumberFormat API.
    return double.parse(rounded.toStringAsFixed(decimalDigits));
  }
}
