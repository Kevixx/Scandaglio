import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Displays stock, needed quantity, and leftover/shortage for one ingredient
/// in the production planner.
class LeftoverIngredientTile extends StatelessWidget {
  const LeftoverIngredientTile({
    required this.name,
    required this.leftover,
    required this.status,
    super.key,
  });

  final String name;
  final IngredientLeftover leftover;
  final IngredientProductionStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);
    final theme = Theme.of(context);
    final itemStatus = status;
    final isLimiting = itemStatus?.isLimiting ?? false;
    final isShortage = leftover.isShortage;

    final bg = isShortage
        ? p.dangerSoft
        : isLimiting
        ? p.warningSoft
        : p.surfaceSubtle;
    final borderColor = isShortage
        ? p.danger.withValues(alpha: 0.35)
        : isLimiting
        ? p.warning.withValues(alpha: 0.4)
        : p.border;

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isLimiting)
                StatusPill(
                  label: l10n.productionLimitingLabel,
                  tone: PillTone.warning,
                ),
              if (itemStatus != null)
                Text(
                  l10n.productionAllowsLabel(
                    localizer.portions(itemStatus.possiblePortions, locale),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 22,
            runSpacing: 8,
            children: [
              _MetricSpan(
                label: l10n.productionAvailableColumn,
                value: qtyFmt.formatFriendly(leftover.availableEp),
              ),
              _MetricSpan(
                label: l10n.productionNeededColumn,
                value: qtyFmt.formatFriendly(leftover.requiredEp),
              ),
              _MetricSpan(
                label: l10n.productionLeftoverColumn,
                value: isShortage
                    ? l10n.productionShortageBadge(
                        qtyFmt.formatFriendly(leftover.shortageEp),
                      )
                    : qtyFmt.formatFriendly(leftover.remainingEp),
                valueColor: isShortage ? p.danger : p.positive,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricSpan extends StatelessWidget {
  const _MetricSpan({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
