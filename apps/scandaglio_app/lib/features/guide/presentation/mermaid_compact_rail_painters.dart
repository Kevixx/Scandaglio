import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Horizontal gutter width reserved for the compact portrait tree rail.
const double kCompactRailWidth = 28;

/// X offset (from the leading edge in LTR) where the vertical rail spine sits.
/// Positioned past the `12px` card corner radius so arrowheads land cleanly on
/// the flat border of full-width hub cards.
const double kCompactRailX = 16;

/// Paints one row of a continuous vertical tree rail on compact portrait
/// screens, connecting a stacked fan-in or fan-out card directly to the hub
/// layer with accurate dashed/solid/bidirectional styling.
final class CompactRailBranchPainter extends CustomPainter {
  const CompactRailBranchPainter({
    required this.hasTopTrunk,
    required this.topTrunkBidirectional,
    required this.topTrunkDashed,
    required this.hasBottomTrunk,
    required this.bottomTrunkBidirectional,
    required this.bottomTrunkDashed,
    required this.armBidirectional,
    required this.armDashed,
    required this.armPointsIntoCard,
    required this.bottomGap,
    required this.color,
    required this.head,
    this.textDirection = TextDirection.ltr,
  });

  final bool hasTopTrunk;
  final bool topTrunkBidirectional;
  final bool topTrunkDashed;
  final bool hasBottomTrunk;
  final bool bottomTrunkBidirectional;
  final bool bottomTrunkDashed;
  final bool armBidirectional;
  final bool armDashed;
  final bool armPointsIntoCard;
  final double bottomGap;
  final Color color;
  final Color head;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final isRtl = textDirection == TextDirection.rtl;
    final railX = isRtl ? size.width - kCompactRailX : kCompactRailX;
    final cardEdgeX = isRtl ? 0.0 : size.width;
    final cardCenterY = ((size.height - bottomGap) / 2).clamp(
      0.0,
      size.height,
    );

    if (hasTopTrunk) {
      final paint = _strokePaint(
        topTrunkBidirectional ? head.withValues(alpha: 0.75) : color,
      );
      _drawSegment(
        canvas,
        Offset(railX, 0),
        Offset(railX, cardCenterY),
        paint,
        dashed: topTrunkDashed,
      );
    }

    if (hasBottomTrunk) {
      final paint = _strokePaint(
        bottomTrunkBidirectional ? head.withValues(alpha: 0.75) : color,
      );
      _drawSegment(
        canvas,
        Offset(railX, cardCenterY),
        Offset(railX, size.height),
        paint,
        dashed: bottomTrunkDashed,
      );
    }

    final armPaint = _strokePaint(
      armBidirectional ? head.withValues(alpha: 0.75) : color,
    );
    final armEndX = armPointsIntoCard
        ? (isRtl ? cardEdgeX + 5.0 : cardEdgeX - 5.0)
        : cardEdgeX;
    _drawSegment(
      canvas,
      Offset(railX, cardCenterY),
      Offset(armEndX, cardCenterY),
      armPaint,
      dashed: armDashed,
    );

    if (armPointsIntoCard) {
      _drawHorizontalArrowHead(
        canvas,
        Offset(isRtl ? cardEdgeX + 1.0 : cardEdgeX - 1.0, cardCenterY),
        head,
        pointingLeft: isRtl,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CompactRailBranchPainter old) =>
      old.hasTopTrunk != hasTopTrunk ||
      old.topTrunkBidirectional != topTrunkBidirectional ||
      old.topTrunkDashed != topTrunkDashed ||
      old.hasBottomTrunk != hasBottomTrunk ||
      old.bottomTrunkBidirectional != bottomTrunkBidirectional ||
      old.bottomTrunkDashed != bottomTrunkDashed ||
      old.armBidirectional != armBidirectional ||
      old.armDashed != armDashed ||
      old.armPointsIntoCard != armPointsIntoCard ||
      old.bottomGap != bottomGap ||
      old.color != color ||
      old.head != head ||
      old.textDirection != textDirection;
}

/// Paints the short vertical bridge along [kCompactRailX] connecting a
/// compact multi-card rail group into or out of a single hub card.
final class CompactRailBridgePainter extends CustomPainter {
  const CompactRailBridgePainter({
    required this.color,
    required this.head,
    required this.arrowDown,
    required this.arrowUp,
    this.dashed = false,
    this.bidirectional = false,
    this.textDirection = TextDirection.ltr,
  });

  final Color color;
  final Color head;
  final bool arrowDown;
  final bool arrowUp;
  final bool dashed;
  final bool bidirectional;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final x = textDirection == TextDirection.rtl
        ? size.width - kCompactRailX
        : kCompactRailX;
    final paint = _strokePaint(
      bidirectional ? head.withValues(alpha: 0.75) : color,
    );
    final topY = arrowUp ? 6.0 : 0.0;
    final bottomY = arrowDown ? size.height - 5.0 : size.height;

    _drawSegment(
      canvas,
      Offset(x, topY),
      Offset(x, bottomY),
      paint,
      dashed: dashed,
    );
    if (arrowUp) {
      _drawVerticalArrowHead(canvas, Offset(x, 1), head, pointingUp: true);
    }
    if (arrowDown) {
      _drawVerticalArrowHead(canvas, Offset(x, size.height - 1), head);
    }
  }

  @override
  bool shouldRepaint(covariant CompactRailBridgePainter old) =>
      old.color != color ||
      old.head != head ||
      old.arrowDown != arrowDown ||
      old.arrowUp != arrowUp ||
      old.dashed != dashed ||
      old.bidirectional != bidirectional ||
      old.textDirection != textDirection;
}

Paint _strokePaint(Color color) => Paint()
  ..color = color
  ..strokeWidth = 1.75
  ..strokeCap = StrokeCap.round
  ..style = PaintingStyle.stroke;

void _drawSegment(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  required bool dashed,
}) {
  if (!dashed) {
    canvas.drawLine(start, end, paint);
    return;
  }
  const dashLen = 4.5;
  const gapLen = 3.5;
  final delta = end - start;
  final total = delta.distance;
  if (total <= 0) return;
  final unit = delta / total;
  var cursor = 0.0;
  while (cursor < total) {
    final next = math.min(cursor + dashLen, total);
    canvas.drawLine(start + unit * cursor, start + unit * next, paint);
    cursor += dashLen + gapLen;
  }
}

void _drawVerticalArrowHead(
  Canvas canvas,
  Offset tip,
  Color color, {
  bool pointingUp = false,
}) {
  final dir = pointingUp ? 1.0 : -1.0;
  final arrow = Path()
    ..moveTo(tip.dx, tip.dy)
    ..lineTo(tip.dx - 4.5, tip.dy + dir * 6)
    ..lineTo(tip.dx + 4.5, tip.dy + dir * 6)
    ..close();
  canvas.drawPath(arrow, Paint()..color = color);
}

void _drawHorizontalArrowHead(
  Canvas canvas,
  Offset tip,
  Color color, {
  bool pointingLeft = false,
}) {
  final dir = pointingLeft ? 1.0 : -1.0;
  final arrow = Path()
    ..moveTo(tip.dx, tip.dy)
    ..lineTo(tip.dx + dir * 6, tip.dy - 4.5)
    ..lineTo(tip.dx + dir * 6, tip.dy + 4.5)
    ..close();
  canvas.drawPath(arrow, Paint()..color = color);
}
