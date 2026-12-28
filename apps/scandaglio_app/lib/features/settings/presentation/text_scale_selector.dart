import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Font size multiplier selector with bordered `A-`/`A+` step buttons,
/// fine-grained slider, reset link, and a live sample preview (US-706).
class TextScaleSelector extends StatelessWidget {
  const TextScaleSelector({
    required this.scale,
    required this.onChanged,
    super.key,
  });

  final double scale;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final isDefault = (scale - AppPreferences.defaultTextScale).abs() < 0.001;
    final canDecrease = scale > AppPreferences.minTextScale + 0.001;
    final canIncrease = scale < AppPreferences.maxTextScale - 0.001;
    final formattedMultiplier = _formatMultiplier(l10n.localeName, scale);
    final stepButtonStyle = IconButton.styleFrom(
      minimumSize: const Size(48, 48),
      backgroundColor: p.surfaceSubtle,
      foregroundColor: p.ink,
      disabledBackgroundColor: p.surfaceSubtle.withValues(alpha: 0.55),
      disabledForegroundColor: p.inkMuted.withValues(alpha: 0.45),
      side: BorderSide(color: p.border, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.settingsTextSizeLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.accent.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    formattedMultiplier,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (!isDefault)
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 36),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 10,
                      ),
                    ),
                    onPressed: () => onChanged(AppPreferences.defaultTextScale),
                    child: Text(l10n.settingsTextSizeReset),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            IconButton(
              style: stepButtonStyle,
              tooltip: l10n.settingsTextSizeDecreaseTooltip,
              onPressed: canDecrease ? () => onChanged(scale - 0.1) : null,
              icon: const Icon(Icons.text_decrease_rounded),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Slider(
                value: scale.clamp(
                  AppPreferences.minTextScale,
                  AppPreferences.maxTextScale,
                ),
                min: AppPreferences.minTextScale,
                max: AppPreferences.maxTextScale,
                divisions: 14,
                label: formattedMultiplier,
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              style: stepButtonStyle,
              tooltip: l10n.settingsTextSizeIncreaseTooltip,
              onPressed: canIncrease ? () => onChanged(scale + 0.1) : null,
              icon: const Icon(Icons.text_increase_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsetsDirectional.all(12),
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsTextSizePreviewTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                l10n.settingsTextSizePreviewSubtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatMultiplier(String localeName, double factor) {
    final fmt = NumberFormat('0.##', localeName);
    return '${fmt.format(factor)}×';
  }
}
