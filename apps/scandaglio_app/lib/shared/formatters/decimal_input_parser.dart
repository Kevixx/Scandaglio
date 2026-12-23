import 'package:decimal/decimal.dart';

/// Parses user-entered decimal text accepting both `,` and `.` decimal
/// separators (AGENTS.md §11). Returns `null` when invalid or blank.
final class DecimalInputParser {
  const DecimalInputParser();

  Decimal? tryParse(String raw) {
    final trimmed = raw.trim().replaceAll(' ', '').replaceAll('\u00A0', '');
    if (trimmed.isEmpty) return null;

    final hasComma = trimmed.contains(',');
    final hasDot = trimmed.contains('.');
    String normalized;
    if (hasComma && hasDot) {
      // Treat whichever separator comes last as the decimal mark.
      final lastComma = trimmed.lastIndexOf(',');
      final lastDot = trimmed.lastIndexOf('.');
      if (lastComma > lastDot) {
        normalized = trimmed.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = trimmed.replaceAll(',', '');
      }
    } else if (hasComma) {
      normalized = trimmed.replaceAll(',', '.');
    } else {
      normalized = trimmed;
    }

    return Decimal.tryParse(normalized);
  }
}
