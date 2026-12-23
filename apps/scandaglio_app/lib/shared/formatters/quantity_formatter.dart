import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Formats [Quantity] and [Decimal] values using the active locale (US-704).
final class QuantityFormatter {
  const QuantityFormatter(this.localeName, this.l10n);

  final String localeName;
  final AppLocalizations l10n;

  /// Formats [quantity] in its own unit (e.g. `100 g`, `1.5 kg`).
  String format(Quantity quantity, {int maxDecimals = 2}) {
    final number = formatDecimal(quantity.amount, maxDecimals: maxDecimals);
    final unitLabel = DomainLocalizer(l10n).unit(quantity.unit);
    return '$number $unitLabel';
  }

  /// Formats a base-unit quantity in a human-friendly unit (`>= 1000 g`
  /// displays as `kg`, `>= 1000 ml` displays as `l`).
  String formatFriendly(Quantity quantity) {
    final base = quantity.toBase();
    final threshold = Decimal.fromInt(1000);
    if (base.dimension == Dimension.mass && base.amount.abs() >= threshold) {
      return format(base.convertTo(Unit.kilogram));
    }
    if (base.dimension == Dimension.volume && base.amount.abs() >= threshold) {
      return format(base.convertTo(Unit.litre));
    }
    return format(base);
  }

  /// Formats a plain [Decimal] with locale grouping and decimal marks.
  String formatDecimal(Decimal value, {int maxDecimals = 2}) {
    final rounded = value.round(scale: maxDecimals);
    final formatter = NumberFormat.decimalPattern(localeName)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = maxDecimals;
    return formatter.format(double.parse(rounded.toStringAsFixed(maxDecimals)));
  }

  /// Formats [value] for editable text fields without grouping separators.
  String formatEditable(Decimal value, {int maxDecimals = 3}) {
    final rounded = value.round(scale: maxDecimals);
    return rounded == rounded.truncate()
        ? rounded.truncate().toString()
        : rounded.toString();
  }
}
