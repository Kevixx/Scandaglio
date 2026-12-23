import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Crisp vector flag icon for English (UK) and Italian (IT) that renders
/// identically on Linux, macOS, iOS, Android, and Windows without relying on
/// platform emoji fonts.
class LanguageFlag extends StatelessWidget {
  const LanguageFlag({
    required this.languageCode,
    this.width = 24,
    this.height = 17,
    super.key,
  });

  final String languageCode;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(
          color: p.ink.withValues(alpha: 0.16),
          width: 0.75,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: languageCode == 'it'
            ? const _ItalyFlagPainter()
            : const _UkFlagPainter(),
      ),
    );
  }
}

final class _ItalyFlagPainter extends CustomPainter {
  const _ItalyFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final third = size.width / 3;
    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, third, size.height),
        Paint()..color = const Color(0xFF009246),
      )
      ..drawRect(
        Rect.fromLTWH(third, 0, third, size.height),
        Paint()..color = const Color(0xFFFFFFFF),
      )
      ..drawRect(
        Rect.fromLTWH(third * 2, 0, size.width - third * 2, size.height),
        Paint()..color = const Color(0xFFCE2B37),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

final class _UkFlagPainter extends CustomPainter {
  const _UkFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const navy = Color(0xFF012169);
    const white = Color(0xFFFFFFFF);
    const red = Color(0xFFC8102E);

    // Blue field.
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = navy);

    // White diagonals.
    final whiteDiag = Paint()
      ..color = white
      ..strokeWidth = h * 0.22;
    canvas
      ..drawLine(Offset.zero, Offset(w, h), whiteDiag)
      ..drawLine(Offset(w, 0), Offset(0, h), whiteDiag);

    // Red diagonals + white and red central cross.
    final redDiag = Paint()
      ..color = red
      ..strokeWidth = h * 0.10;
    canvas
      ..drawLine(Offset.zero, Offset(w, h), redDiag)
      ..drawLine(Offset(w, 0), Offset(0, h), redDiag)
      ..drawRect(
        Rect.fromLTWH(0, h * 0.34, w, h * 0.32),
        Paint()..color = white,
      )
      ..drawRect(
        Rect.fromLTWH(w * 0.39, 0, w * 0.22, h),
        Paint()..color = white,
      )
      ..drawRect(
        Rect.fromLTWH(0, h * 0.40, w, h * 0.20),
        Paint()..color = red,
      )
      ..drawRect(
        Rect.fromLTWH(w * 0.43, 0, w * 0.14, h),
        Paint()..color = red,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
