import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Clean metric readout with tabular numerals and optional semantic accent.
class KpiTile extends StatelessWidget {
  const KpiTile({
    required this.label,
    required this.value,
    this.accentColor,
    this.subtitle,
    this.labelTrailing,
    this.prominent = false,
    super.key,
  });

  final String label;
  final String value;
  final Color? accentColor;
  final String? subtitle;
  final Widget? labelTrailing;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: prominent ? 18 : 14,
        vertical: prominent ? 14 : 11,
      ),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor == null
              ? p.border
              : accentColor!.withValues(alpha: 0.35), // Checked non-null above.
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (labelTrailing == null)
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(color: p.inkMuted),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: p.inkMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                labelTrailing!,
              ],
            ),
          const SizedBox(height: 4),
          Text(
            value,
            style:
                (prominent
                        ? theme.textTheme.headlineMedium
                        : theme.textTheme.titleLarge)
                    ?.copyWith(
                      color: accentColor ?? p.ink,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!, // Checked non-null above.
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
