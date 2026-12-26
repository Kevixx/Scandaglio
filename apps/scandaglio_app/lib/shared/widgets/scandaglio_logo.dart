import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Vector brand mark matching `assets/images/scandaglio_logo.svg`:
/// concentric culinary plate arcs parted cleanly around a nautical sounding
/// line, anchor eyelet ring, and faceted plumb bob (*scandaglio* = sounding
/// line measuring true depth).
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

  static double _rad(double degrees) => degrees * math.pi / 180.0;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas
      ..save()
      ..scale(s, s);

    // Rounded terracotta gradient badge with subtle ceramic sheen & inner rim.
    const badgeRect = Rect.fromLTWH(2, 2, 60, 60);
    final badgeRRect = RRect.fromRectAndRadius(
      badgeRect,
      const Radius.circular(15),
    );
    final badgePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: [0.0, 0.52, 1.0],
        colors: [Color(0xFFDD6D43), Color(0xFFC04E28), Color(0xFF8F3416)],
      ).createShader(badgeRect);
    final sheenPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.44, -0.64),
        radius: 1.44,
        stops: [0.0, 0.55, 1.0],
        colors: [Color(0x29FFF5EE), Color(0x08FFF5EE), Color(0x00000000)],
      ).createShader(badgeRect);
    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas
      ..drawRRect(badgeRRect, badgePaint)
      ..drawRRect(badgeRRect, sheenPaint)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.75, 2.75, 58.5, 58.5),
          const Radius.circular(14.25),
        ),
        rimPaint,
      );

    final outerRect = Rect.fromCircle(
      center: const Offset(32, 31),
      radius: 18.6,
    );
    final innerRect = Rect.fromCircle(
      center: const Offset(32, 31),
      radius: 12.1,
    );

    final plumbFull = Path()
      ..moveTo(32, 37.2)
      ..lineTo(38.6, 44.6)
      ..lineTo(32, 53.8)
      ..lineTo(25.4, 44.6)
      ..close();

    // Subtle grounded shadow behind primary white emblem.
    final shadowColor = const Color(0xFF3F1305).withValues(alpha: 0.20);
    canvas
      ..save()
      ..translate(0, 1.2)
      ..drawArc(
        innerRect,
        _rad(140),
        _rad(112),
        false,
        Paint()
          ..color = shadowColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.7
          ..strokeCap = StrokeCap.round,
      )
      ..drawArc(
        innerRect,
        _rad(288),
        _rad(112),
        false,
        Paint()
          ..color = shadowColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.7
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        const Offset(32, 15.6),
        const Offset(32, 38.2),
        Paint()
          ..color = shadowColor
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        const Offset(32, 12.4),
        2.7,
        Paint()
          ..color = shadowColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      )
      ..drawPath(plumbFull, Paint()..color = shadowColor)
      ..restore();

    // Outer concentric plate rim parted around top eyelet & bottom plumb bob.
    final outerArcPaint = Paint()
      ..color = const Color(0xFFFFF8F3).withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(outerRect, _rad(140), _rad(108), false, outerArcPaint)
      ..drawArc(outerRect, _rad(292), _rad(108), false, outerArcPaint);

    // Inner concentric plate arcs parted cleanly for the sounding line.
    final innerArcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.7
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(innerRect, _rad(140), _rad(112), false, innerArcPaint)
      ..drawArc(innerRect, _rad(288), _rad(112), false, innerArcPaint)
      // Vertical sounding line & hollow top anchor eyelet ring.
      ..drawLine(
        const Offset(32, 15.6),
        const Offset(32, 38.2),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        const Offset(32, 12.4),
        2.7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );

    // Sculpted faceted plumb bob (bright left facet, warm shaded right facet).
    final plumbLeft = Path()
      ..moveTo(32, 37.2)
      ..lineTo(25.4, 44.6)
      ..lineTo(32, 53.8)
      ..close();
    final plumbRight = Path()
      ..moveTo(32, 37.2)
      ..lineTo(38.6, 44.6)
      ..lineTo(32, 53.8)
      ..close();
    final plumbShadePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment(1, 0.1),
        colors: [Color(0xFFFAF0EA), Color(0xFFECCBBC)],
      ).createShader(const Rect.fromLTWH(32, 37.2, 6.6, 16.6));

    canvas
      ..drawPath(plumbLeft, Paint()..color = Colors.white)
      ..drawPath(plumbRight, plumbShadePaint)
      ..drawCircle(
        const Offset(32, 44.6),
        1.95,
        Paint()..color = const Color(0xFFA63F1E),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
