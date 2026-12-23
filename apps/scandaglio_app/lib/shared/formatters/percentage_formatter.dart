import 'package:intl/intl.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Formats [Percentage] values for display using the active locale (US-704).
final class PercentageFormatter {
  const PercentageFormatter(this.localeName);

  final String localeName;

  /// Formats [percentage] with [decimalDigits] (default 1, e.g. `18.7%`).
  String format(Percentage percentage, {int decimalDigits = 1}) {
    final roundedFraction = percentage.fraction.round(scale: decimalDigits + 2);
    final formatter = NumberFormat.decimalPercentPattern(
      locale: localeName,
      decimalDigits: decimalDigits,
    );
    return formatter.format(
      double.parse(roundedFraction.toStringAsFixed(decimalDigits + 2)),
    );
  }

  /// Formats a whole or fractional percent cleanly without trailing `.0`.
  String formatCompact(Percentage percentage) {
    final percent = percentage.percent.round(scale: 1);
    final hasFraction = percent != percent.truncate();
    return format(percentage, decimalDigits: hasFraction ? 1 : 0);
  }

  /// Formats [percentage] as a plain numeric string for text fields.
  String formatEditable(Percentage percentage) {
    final value = percentage.percent.round(scale: 2);
    return value == value.truncate()
        ? value.truncate().toString()
        : value.toString();
  }
}
