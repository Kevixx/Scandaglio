import 'package:material_ui/material_ui.dart';

/// Responsive header layout that places [leading] and [trailing] side-by-side
/// when there is enough effective horizontal room, and automatically stacks
/// [trailing] underneath [leading] on narrow screens or enlarged text scales
/// so titles never collapse into cramped vertical letter stacks.
class ResponsiveHeader extends StatelessWidget {
  const ResponsiveHeader({
    required this.leading,
    this.trailing,
    this.stackBelow = 360,
    this.horizontalGap = 12,
    this.verticalGap = 8,
    this.rowCrossAxisAlignment = CrossAxisAlignment.center,
    this.stackedTrailingAlignment = CrossAxisAlignment.start,
    super.key,
  });

  final Widget leading;
  final Widget? trailing;

  /// Effective logical width (`constraints.maxWidth / textScale`) below which
  /// [trailing] moves underneath [leading].
  final double stackBelow;

  final double horizontalGap;
  final double verticalGap;
  final CrossAxisAlignment rowCrossAxisAlignment;
  final CrossAxisAlignment stackedTrailingAlignment;

  @override
  Widget build(BuildContext context) {
    final trailingWidget = trailing;
    if (trailingWidget == null) return leading;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 3.0);
        final effectiveWidth = constraints.maxWidth / textScale;
        if (effectiveWidth < stackBelow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              SizedBox(height: verticalGap),
              Align(
                alignment: stackedTrailingAlignment == CrossAxisAlignment.end
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: trailingWidget,
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: rowCrossAxisAlignment,
          children: [
            Expanded(child: leading),
            SizedBox(width: horizontalGap),
            trailingWidget,
          ],
        );
      },
    );
  }
}
