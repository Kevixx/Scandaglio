import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Visual styling descriptor for a single branch in a fan-in or fan-out
/// flowchart connector.
@immutable
final class FlowchartBranchStyle {
  const FlowchartBranchStyle({
    this.bidirectional = false,
    this.dashed = false,
  });

  final bool bidirectional;
  final bool dashed;

  @override
  bool operator ==(Object other) =>
      other is FlowchartBranchStyle &&
      other.bidirectional == bidirectional &&
      other.dashed == dashed;

  @override
  int get hashCode => Object.hash(bidirectional, dashed);
}

/// Paints a centered vertical connector with downward (and optional upward)
/// arrowheads.
final class VerticalArrowPainter extends CustomPainter {
  const VerticalArrowPainter({
    required this.color,
    required this.head,
    this.bidirectional = false,
    this.dashed = false,
  });

  final Color color;
  final Color head;
  final bool bidirectional;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final strokeColor = bidirectional ? head.withValues(alpha: 0.7) : color;
    final paint = _strokePaint(strokeColor);
    final topY = bidirectional ? 6.0 : 0.0;
    final bottomY = size.height - 5;
    _drawSegment(
      canvas,
      Offset(x, topY),
      Offset(x, bottomY),
      paint,
      dashed: dashed,
    );
    if (bidirectional) {
      _drawArrowHead(canvas, Offset(x, 1), head, pointingUp: true);
    }
    _drawArrowHead(canvas, Offset(x, size.height - 1), head);
  }

  @override
  bool shouldRepaint(covariant VerticalArrowPainter old) =>
      old.color != color ||
      old.head != head ||
      old.bidirectional != bidirectional ||
      old.dashed != dashed;
}

/// Paints vertical stems exiting N top cards (with upward arrowheads for
/// bidirectional branches) down into the per-branch label pill row.
final class FanInTopStemsPainter extends CustomPainter {
  const FanInTopStemsPainter({
    required this.branches,
    required this.gap,
    required this.color,
    required this.head,
  });

  final List<FlowchartBranchStyle> branches;
  final double gap;
  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    final xs = _columnCenters(size.width, branches.length, gap);
    for (var i = 0; i < branches.length; i++) {
      final branch = branches[i];
      final x = xs[i];
      final stroke = _strokePaint(
        branch.bidirectional ? head.withValues(alpha: 0.7) : color,
      );
      final topY = branch.bidirectional ? 6.0 : 0.0;
      _drawSegment(
        canvas,
        Offset(x, topY),
        Offset(x, size.height),
        stroke,
        dashed: branch.dashed,
      );
      if (branch.bidirectional) {
        _drawArrowHead(canvas, Offset(x, 1), head, pointingUp: true);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FanInTopStemsPainter old) =>
      old.gap != gap ||
      old.color != color ||
      old.head != head ||
      !_sameBranches(old.branches, branches);
}

/// Paints N parallel branches converging into a single centered trunk with a
/// downward arrowhead entering the hub card below.
final class FanInCollectorPainter extends CustomPainter {
  const FanInCollectorPainter({
    required this.branches,
    required this.gap,
    required this.color,
    required this.head,
  });

  final List<FlowchartBranchStyle> branches;
  final double gap;
  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    if (branches.isEmpty) return;
    final xs = _columnCenters(size.width, branches.length, gap);
    final midX = size.width / 2;
    final midY = size.height * 0.46;

    // Draw dashed/outer arms first so solid bidirectional lines paint cleanly
    // on top at the central junction.
    final order = [
      for (var i = 0; i < branches.length; i++)
        if (!branches[i].bidirectional) i,
      for (var i = 0; i < branches.length; i++)
        if (branches[i].bidirectional) i,
    ];
    for (final i in order) {
      final branch = branches[i];
      final x = xs[i];
      final stroke = _strokePaint(
        branch.bidirectional ? head.withValues(alpha: 0.7) : color,
      );
      _drawSegment(
        canvas,
        Offset(x, 0),
        Offset(x, midY),
        stroke,
        dashed: branch.dashed,
      );
      if ((x - midX).abs() > 0.5) {
        _drawSegment(
          canvas,
          Offset(x, midY),
          Offset(midX, midY),
          stroke,
          dashed: branch.dashed,
        );
      }
    }

    final anySolid = branches.any((b) => !b.dashed);
    final anyBidi = branches.any((b) => b.bidirectional);
    final trunkPaint = _strokePaint(
      anyBidi ? head.withValues(alpha: 0.7) : color,
    );
    _drawSegment(
      canvas,
      Offset(midX, midY),
      Offset(midX, size.height - 5),
      trunkPaint,
      dashed: !anySolid,
    );
    _drawArrowHead(canvas, Offset(midX, size.height - 1), head);
  }

  @override
  bool shouldRepaint(covariant FanInCollectorPainter old) =>
      old.gap != gap ||
      old.color != color ||
      old.head != head ||
      !_sameBranches(old.branches, branches);
}

/// Paints a single centered trunk exiting the hub card (with an upward
/// arrowhead if any child branch is bidirectional) and splitting into N arms.
final class FanOutDistributorPainter extends CustomPainter {
  const FanOutDistributorPainter({
    required this.branches,
    required this.gap,
    required this.color,
    required this.head,
  });

  final List<FlowchartBranchStyle> branches;
  final double gap;
  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    if (branches.isEmpty) return;
    final xs = _columnCenters(size.width, branches.length, gap);
    final midX = size.width / 2;
    final midY = size.height * 0.52;
    final anyBidi = branches.any((b) => b.bidirectional);
    final anySolid = branches.any((b) => !b.dashed);

    final trunkPaint = _strokePaint(
      anyBidi ? head.withValues(alpha: 0.7) : color,
    );
    final topY = anyBidi ? 6.0 : 0.0;
    _drawSegment(
      canvas,
      Offset(midX, topY),
      Offset(midX, midY),
      trunkPaint,
      dashed: !anySolid,
    );
    if (anyBidi) {
      _drawArrowHead(canvas, Offset(midX, 1), head, pointingUp: true);
    }

    for (var i = 0; i < branches.length; i++) {
      final branch = branches[i];
      final x = xs[i];
      final stroke = _strokePaint(
        branch.bidirectional ? head.withValues(alpha: 0.7) : color,
      );
      if ((x - midX).abs() > 0.5) {
        _drawSegment(
          canvas,
          Offset(midX, midY),
          Offset(x, midY),
          stroke,
          dashed: branch.dashed,
        );
      }
      _drawSegment(
        canvas,
        Offset(x, midY),
        Offset(x, size.height),
        stroke,
        dashed: branch.dashed,
      );
    }
  }

  @override
  bool shouldRepaint(covariant FanOutDistributorPainter old) =>
      old.gap != gap ||
      old.color != color ||
      old.head != head ||
      !_sameBranches(old.branches, branches);
}

/// Paints the lower stems exiting the per-branch pill row with downward
/// arrowheads entering each target card.
final class FanOutBottomTipsPainter extends CustomPainter {
  const FanOutBottomTipsPainter({
    required this.branches,
    required this.gap,
    required this.color,
    required this.head,
  });

  final List<FlowchartBranchStyle> branches;
  final double gap;
  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    final xs = _columnCenters(size.width, branches.length, gap);
    for (var i = 0; i < branches.length; i++) {
      final branch = branches[i];
      final x = xs[i];
      final stroke = _strokePaint(
        branch.bidirectional ? head.withValues(alpha: 0.7) : color,
      );
      _drawSegment(
        canvas,
        Offset(x, 0),
        Offset(x, size.height - 5),
        stroke,
        dashed: branch.dashed,
      );
      _drawArrowHead(canvas, Offset(x, size.height - 1), head);
    }
  }

  @override
  bool shouldRepaint(covariant FanOutBottomTipsPainter old) =>
      old.gap != gap ||
      old.color != color ||
      old.head != head ||
      !_sameBranches(old.branches, branches);
}

Paint _strokePaint(Color color) => Paint()
  ..color = color
  ..strokeWidth = 1.65
  ..strokeCap = StrokeCap.round
  ..style = PaintingStyle.stroke;

List<double> _columnCenters(double width, int count, double gap) {
  if (count <= 0) return const [];
  if (count == 1) return [width / 2];
  final colWidth = (width - gap * (count - 1)) / count;
  return [for (var i = 0; i < count; i++) i * (colWidth + gap) + colWidth / 2];
}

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

void _drawArrowHead(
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

bool _sameBranches(
  List<FlowchartBranchStyle> a,
  List<FlowchartBranchStyle> b,
) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
