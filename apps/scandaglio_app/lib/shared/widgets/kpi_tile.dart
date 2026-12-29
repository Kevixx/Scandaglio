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
    this.onTap,
    this.tapTooltip,
    this.prominent = false,
    super.key,
  });

  final String label;
  final String value;
  final Color? accentColor;
  final String? subtitle;
  final Widget? labelTrailing;
  final VoidCallback? onTap;
  final String? tapTooltip;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final radius = BorderRadius.circular(12);
    final borderColor = accentColor == null
        ? p.border
        : accentColor!.withValues(alpha: 0.35); // Checked non-null above.

    final content = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: prominent ? 18 : 14,
        vertical: prominent ? 14 : 11,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (labelTrailing == null && onTap == null)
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
                if (labelTrailing != null) ...[
                  const SizedBox(width: 4),
                  labelTrailing!,
                ],
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.edit_outlined, size: 14, color: p.inkMuted),
                ],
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

    final tile = Material(
      color: p.surfaceSubtle,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );

    if (onTap == null || tapTooltip == null) return tile;
    return Tooltip(
      message: tapTooltip,
      child: Semantics(button: true, label: tapTooltip, child: tile),
    );
  }
}
