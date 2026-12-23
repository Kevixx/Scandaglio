import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Proportional bar chart visualizing how a €12.00 menu price splits into
/// plate cost (17%), VAT (9%), and profit per plate (74%).
class PriceBreakdownChart extends StatelessWidget {
  const PriceBreakdownChart({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.guideChartSubtitle, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 22,
            child: Row(
              children: [
                Expanded(flex: 17, child: Container(color: p.accent)),
                const SizedBox(width: 2),
                Expanded(flex: 9, child: Container(color: p.warning)),
                const SizedBox(width: 2),
                Expanded(flex: 74, child: Container(color: p.positive)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            _LegendDot(color: p.accent, label: l10n.guideChartCostSegment),
            _LegendDot(color: p.warning, label: l10n.guideChartVatSegment),
            _LegendDot(color: p.positive, label: l10n.guideChartProfitSegment),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}
