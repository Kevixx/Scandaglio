import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Font size multiplier selector with quick preset pills, accessible `-`/`+`
/// buttons, fine-grained slider, and a live sample preview (US-706).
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
        const SizedBox(height: 8),
        _buildPresetRow(context, l10n.localeName, p),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: l10n.settingsTextSizeDecreaseTooltip,
              onPressed: canDecrease ? () => onChanged(scale - 0.1) : null,
              icon: const Icon(Icons.text_decrease_rounded),
            ),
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
            IconButton(
              tooltip: l10n.settingsTextSizeIncreaseTooltip,
              onPressed: canIncrease ? () => onChanged(scale + 0.1) : null,
              icon: const Icon(Icons.text_increase_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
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

  Widget _buildPresetRow(
    BuildContext context,
    String localeName,
    AppPalette p,
  ) => Row(
    children: [
      for (var i = 0; i < AppPreferences.textScalePresets.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: _PresetButton(
            label: _formatMultiplier(
              localeName,
              AppPreferences.textScalePresets[i],
            ),
            selected: (scale - AppPreferences.textScalePresets[i]).abs() < 0.01,
            onTap: () => onChanged(AppPreferences.textScalePresets[i]),
          ),
        ),
      ],
    ],
  );

  static String _formatMultiplier(String localeName, double factor) {
    final fmt = NumberFormat('0.##', localeName);
    return '${fmt.format(factor)}×';
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? p.accentSoft : p.surfaceSubtle,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: selected ? p.accent : p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? p.accent : p.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
