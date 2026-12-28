import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Semantic color tone for [StatusPill].
enum PillTone { accent, positive, warning, danger, neutral }

/// Clean, compact tinted badge replacing bulky Material chips.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.tone = PillTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final PillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final (bg, fg) = switch (tone) {
      PillTone.accent => (p.accentSoft, p.accent),
      PillTone.positive => (p.positiveSoft, p.positive),
      PillTone.warning => (p.warningSoft, p.warning),
      PillTone.danger => (p.dangerSoft, p.danger),
      PillTone.neutral => (p.surfaceSubtle, p.inkMuted),
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
