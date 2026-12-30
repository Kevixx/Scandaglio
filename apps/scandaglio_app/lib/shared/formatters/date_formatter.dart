import 'package:intl/intl.dart';

/// Formats UTC instants in local time using the active locale (US-704).
final class DateFormatter {
  const DateFormatter(this.localeName);

  final String localeName;

  /// Short localized date, e.g. `Dec 22, 2026`.
  String formatDate(DateTime utcDate) =>
      DateFormat.yMMMd(localeName).format(utcDate.toLocal());

  /// Short localized time, e.g. `10:30`.
  String formatTime(DateTime utcDate) =>
      DateFormat.Hm(localeName).format(utcDate.toLocal());

  /// Short localized date and time, e.g. `Dec 24, 2026 10:30`.
  String formatDateTime(DateTime utcDate) =>
      DateFormat.yMMMd(localeName).add_Hm().format(utcDate.toLocal());
}
