import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Vector brand mark matching `assets/images/scandaglio_logo.svg`:
/// concentric culinary plate arcs with a calibrated nautical sounding line
/// and plumb bob (*scandaglio* = sounding line measuring true depth).
class ScandaglioLogo extends StatelessWidget {
  const ScandaglioLogo({this.size = 38, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Scandaglio',
    child: SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _ScandaglioLogoPainter()),
    ),
  );
}

final class _ScandaglioLogoPainter extends CustomPainter {
  const _ScandaglioLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas
      ..save()
      ..scale(s, s);

    // Rounded terracotta gradient badge.
    const badgeRect = Rect.fromLTWH(2, 2, 60, 60);
    final badgePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD4653F), Color(0xFFA84321)],
      ).createShader(badgeRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(badgeRect, const Radius.circular(15)),
      badgePaint,
    );

    // Outer subtle plate rim (open at bottom for the plumb bob).
    final outerArcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(32, 30), radius: 18),
      math.pi * 0.78,
      math.pi * 1.44,
      false,
      outerArcPaint,
    );

    // Inner crisp plate arc.
    final innerArcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(32, 30), radius: 12),
      math.pi * 0.80,
      math.pi * 1.40,
      false,
      innerArcPaint,
    );

    // Calibration ticks along the sounding line.
    final tick1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final tick2 = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(28.5, 22.5), const Offset(35.5, 22.5), tick1)
      ..drawLine(const Offset(29.8, 28.5), const Offset(34.2, 28.5), tick2);

    // Vertical sounding line.
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(32, 15.5),
      const Offset(32, 38.5),
      linePaint,
    );

    // Top anchor eyelet.
    final whiteFill = Paint()..color = Colors.white;
    canvas.drawCircle(const Offset(32, 14), 2.6, whiteFill);

    // Sounding plumb bob diamond + inset terracotta core.
    final plumb = Path()
      ..moveTo(32, 37.5)
      ..lineTo(38.8, 45.2)
      ..lineTo(32, 52.8)
      ..lineTo(25.2, 45.2)
      ..close();
    canvas
      ..drawPath(plumb, whiteFill)
      ..drawCircle(
        const Offset(32, 45.2),
        2.1,
        Paint()..color = const Color(0xFFB54925),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
