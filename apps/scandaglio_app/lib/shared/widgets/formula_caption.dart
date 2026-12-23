import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Markdown-style multi-line equation block with left accent rail, monospace
/// alignment, operator tinting (`=`, `×`, `÷`, `−`, `+`, `→`), and `**bold**`
/// highlights for key values.
class FormulaCaption extends StatelessWidget {
  const FormulaCaption({
    required this.text,
    this.showHeader = true,
    super.key,
  });

  final String text;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final lines = text
        .split('\n')
        .map((line) => line.trimRight())
        .where((line) => line.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: p.accent),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.functions_rounded,
                            size: 13,
                            color: p.accent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            l10n.formulaBlockLabel.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    for (var i = 0; i < lines.length; i++) ...[
                      if (i > 0) const SizedBox(height: 4),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Text.rich(
                          TextSpan(
                            children: parseFormulaSpans(
                              lines[i],
                              baseStyle: TextStyle(
                                fontFamily: AppTheme.monoFont,
                                fontSize: 12.5,
                                height: 1.45,
                                color: p.inkMuted,
                              ),
                              boldColor: p.ink,
                              operatorColor: p.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Parses lightweight inline Markdown (`**bold**`) plus math operators
  /// (`=`, `×`, `÷`, `−`, `+`, `→`) into styled [InlineSpan]s.
  static List<InlineSpan> parseFormulaSpans(
    String line, {
    required TextStyle baseStyle,
    required Color boldColor,
    required Color operatorColor,
    bool highlightOperators = true,
  }) {
    final spans = <InlineSpan>[];
    final boldPattern = RegExp(r'\*\*(.+?)\*\*');
    var cursor = 0;

    for (final match in boldPattern.allMatches(line)) {
      if (match.start > cursor) {
        _appendPlain(
          spans,
          line.substring(cursor, match.start),
          baseStyle: baseStyle,
          operatorColor: operatorColor,
          highlightOperators: highlightOperators,
        );
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: baseStyle.copyWith(
            color: boldColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      cursor = match.end;
    }

    if (cursor < line.length) {
      _appendPlain(
        spans,
        line.substring(cursor),
        baseStyle: baseStyle,
        operatorColor: operatorColor,
        highlightOperators: highlightOperators,
      );
    }
    return spans;
  }

  static void _appendPlain(
    List<InlineSpan> spans,
    String segment, {
    required TextStyle baseStyle,
    required Color operatorColor,
    required bool highlightOperators,
  }) {
    if (!highlightOperators) {
      spans.add(TextSpan(text: segment, style: baseStyle));
      return;
    }
    final opPattern = RegExp('[=×÷−+→]');
    var cursor = 0;
    for (final match in opPattern.allMatches(segment)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: segment.substring(cursor, match.start),
            style: baseStyle,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: baseStyle.copyWith(
            color: operatorColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < segment.length) {
      spans.add(TextSpan(text: segment.substring(cursor), style: baseStyle));
    }
  }
}
