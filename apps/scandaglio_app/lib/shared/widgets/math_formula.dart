import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Composable mathematical notation AST rendered with bundled STIX Two Text
/// serif math typography, stacked fractions, subscripts, summations, and
/// auto-scaling parentheses / floor brackets.
@immutable
sealed class MathNode {
  const MathNode();
}

/// Plain, italic, or bold mathematical text (numbers, units, values).
final class MathText extends MathNode {
  const MathText(
    this.text, {
    this.italic = false,
    this.bold = false,
    this.accent = false,
  });

  final String text;
  final bool italic;
  final bool bold;
  final bool accent;
}

/// Mathematical variable symbol with an optional subscript, e.g. `P_net`.
final class MathSym extends MathNode {
  const MathSym(this.base, {this.sub, this.italic = true});

  final String base;
  final String? sub;
  final bool italic;
}

/// Spaced mathematical operator (`=`, `+`, `−`, `·`, `×`, `→`).
final class MathOp extends MathNode {
  const MathOp(this.symbol, {this.accent = false});

  final String symbol;
  final bool accent;
}

/// Stacked mathematical fraction with a horizontal vinculum bar.
final class MathFrac extends MathNode {
  const MathFrac({required this.numerator, required this.denominator});

  final MathNode numerator;
  final MathNode denominator;
}

/// Horizontal sequence of mathematical nodes aligned on the math center axis.
final class MathRow extends MathNode {
  const MathRow(this.children);

  final List<MathNode> children;
}

/// Mathematical summation sign (`∑`) with an optional index cleanly beneath.
final class MathSum extends MathNode {
  const MathSum({this.lower = 'i'});

  final String lower;
}

/// Delimiter style for [MathGroup] that scales vertically to match its child.
enum MathDelimiter {
  /// Curved mathematical parentheses `( ... )`.
  parens,

  /// Floor brackets `⌊ ... ⌋` (round down to nearest integer).
  floor,
}

/// Grouping expression whose delimiters stretch vertically to wrap tall
/// fractions or summations cleanly.
final class MathGroup extends MathNode {
  const MathGroup(
    this.child, {
    this.delimiter = MathDelimiter.parens,
  });

  final MathNode child;
  final MathDelimiter delimiter;
}

/// One equation line with an optional short caption above it (e.g.
/// "Option 1 — Adding a % on top of cost").
@immutable
final class MathEquationLine {
  const MathEquationLine({required this.node, this.caption});

  final MathNode node;
  final String? caption;
}

/// One formatted symbol + plain-language explanation shown in the glossary
/// underneath an equation block.
@immutable
final class MathLegendItem {
  const MathLegendItem({required this.symbol, required this.description});

  final MathNode symbol;
  final String description;
}

/// Renders one or more genuine mathematical equations in a framed card using
/// `STIXTwoText` with stacked fractions, auto-scaling delimiters, and a
/// structured symbol legend.
class MathFormulaBlock extends StatelessWidget {
  const MathFormulaBlock({
    required this.equations,
    this.legendItems = const [],
    this.showHeader = true,
    super.key,
  });

  final List<MathEquationLine> equations;
  final List<MathLegendItem> legendItems;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final theme = Theme.of(context);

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
                  horizontal: 16,
                  vertical: 14,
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
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: p.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    for (var i = 0; i < equations.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      if (equations[i].caption != null) ...[
                        Text(
                          equations[i].caption!, // Checked non-null above.
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: p.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 5),
                      ],
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _MathNodeView(
                          node: equations[i].node,
                          palette: p,
                          fontSize: 17.5,
                        ),
                      ),
                    ],
                    if (legendItems.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Divider(color: p.border, height: 1),
                      const SizedBox(height: 10),
                      for (var i = 0; i < legendItems.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        _LegendRow(item: legendItems[i], palette: p),
                      ],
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
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.item, required this.palette});

  final MathLegendItem item;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 46),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _MathNodeView(
            node: item.symbol,
            palette: palette,
            fontSize: 14,
          ),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        '—',
        style: TextStyle(color: palette.inkMuted, fontSize: 12.5),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          item.description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: palette.inkMuted,
            fontSize: 12.5,
          ),
        ),
      ),
    ],
  );
}

class _MathNodeView extends StatelessWidget {
  const _MathNodeView({
    required this.node,
    required this.palette,
    required this.fontSize,
  });

  final MathNode node;
  final AppPalette palette;
  final double fontSize;

  @override
  Widget build(BuildContext context) => switch (node) {
    MathText(:final text, :final italic, :final bold, :final accent) => Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.mathFont,
        fontSize: fontSize,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        color: accent ? palette.accent : palette.ink,
        height: 1.2,
      ),
    ),
    MathSym(:final base, :final sub, :final italic) => Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (base.isNotEmpty)
          Text(
            base,
            style: TextStyle(
              fontFamily: AppTheme.mathFont,
              fontSize: fontSize,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              color: palette.ink,
              height: 1.15,
            ),
          ),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.only(left: 1),
            child: Transform.translate(
              offset: const Offset(0, 2),
              child: Text(
                sub,
                style: TextStyle(
                  fontFamily: AppTheme.mathFont,
                  fontSize: fontSize * 0.66,
                  fontStyle: FontStyle.normal,
                  color: palette.inkMuted,
                  height: 1.05,
                ),
              ),
            ),
          ),
      ],
    ),
    MathOp(:final symbol, :final accent) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        symbol,
        style: TextStyle(
          fontFamily: AppTheme.mathFont,
          fontSize: fontSize,
          fontWeight: accent ? FontWeight.w600 : FontWeight.w400,
          color: accent ? palette.accent : palette.inkMuted,
          height: 1.2,
        ),
      ),
    ),
    MathFrac(:final numerator, :final denominator) => IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
            child: _MathNodeView(
              node: numerator,
              palette: palette,
              fontSize: fontSize * 0.9,
            ),
          ),
          Container(
            height: 1.25,
            color: palette.ink.withValues(alpha: 0.75),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
            child: _MathNodeView(
              node: denominator,
              palette: palette,
              fontSize: fontSize * 0.9,
            ),
          ),
        ],
      ),
    ),
    MathRow(:final children) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final child in children)
          _MathNodeView(
            node: child,
            palette: palette,
            fontSize: fontSize,
          ),
      ],
    ),
    MathSum(:final lower) => Padding(
      padding: const EdgeInsets.only(right: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '∑',
            style: TextStyle(
              fontFamily: AppTheme.mathFont,
              fontSize: fontSize * 1.32,
              color: palette.accent,
              height: 1,
            ),
          ),
          Text(
            lower,
            style: TextStyle(
              fontFamily: AppTheme.mathFont,
              fontSize: fontSize * 0.62,
              fontStyle: FontStyle.italic,
              color: palette.inkMuted,
              height: 0.95,
            ),
          ),
        ],
      ),
    ),
    MathGroup(:final child, :final delimiter) => IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ScaledDelimiter(
            delimiter: delimiter,
            isLeft: true,
            color: palette.inkMuted,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
            child: Center(
              child: _MathNodeView(
                node: child,
                palette: palette,
                fontSize: fontSize,
              ),
            ),
          ),
          _ScaledDelimiter(
            delimiter: delimiter,
            isLeft: false,
            color: palette.inkMuted,
          ),
        ],
      ),
    ),
  };
}

/// Draws smooth, height-matched parentheses `(` `)` or floor brackets `⌊` `⌋`
/// that scale naturally around summations and stacked fractions.
class _ScaledDelimiter extends StatelessWidget {
  const _ScaledDelimiter({
    required this.delimiter,
    required this.isLeft,
    required this.color,
  });

  final MathDelimiter delimiter;
  final bool isLeft;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 8,
    child: CustomPaint(
      painter: _DelimiterPainter(
        delimiter: delimiter,
        isLeft: isLeft,
        color: color,
      ),
    ),
  );
}

final class _DelimiterPainter extends CustomPainter {
  const _DelimiterPainter({
    required this.delimiter,
    required this.isLeft,
    required this.color,
  });

  final MathDelimiter delimiter;
  final bool isLeft;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    const top = 2.0;
    final bottom = size.height - 2.0;
    if (bottom <= top) return;

    if (delimiter == MathDelimiter.parens) {
      final path = Path();
      if (isLeft) {
        path
          ..moveTo(size.width - 1.5, top)
          ..quadraticBezierTo(1.2, size.height / 2, size.width - 1.5, bottom);
      } else {
        path
          ..moveTo(1.5, top)
          ..quadraticBezierTo(
            size.width - 1.2,
            size.height / 2,
            1.5,
            bottom,
          );
      }
      canvas.drawPath(path, paint);
      return;
    }

    // Floor bracket: vertical bar + short inward foot at bottom.
    final path = Path();
    if (isLeft) {
      path
        ..moveTo(2.2, top)
        ..lineTo(2.2, bottom)
        ..lineTo(size.width - 1, bottom);
    } else {
      path
        ..moveTo(size.width - 2.2, top)
        ..lineTo(size.width - 2.2, bottom)
        ..lineTo(1, bottom);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DelimiterPainter old) =>
      old.delimiter != delimiter || old.isLeft != isLeft || old.color != color;
}
