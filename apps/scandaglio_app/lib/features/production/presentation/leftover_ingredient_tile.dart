import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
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
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);
    final theme = Theme.of(context);
    final itemStatus = status;
    final isLimiting = itemStatus?.isLimiting ?? false;
    final isShortage = leftover.isShortage;

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: isShortage
            ? theme.colorScheme.errorContainer.withValues(alpha: 0.45)
            : isLimiting
            ? theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isLimiting)
                Chip(
                  label: Text(l10n.productionLimitingLabel),
                  visualDensity: VisualDensity.compact,
                ),
              if (itemStatus != null)
                Text(
                  l10n.productionAllowsLabel(
                    localizer.portions(itemStatus.possiblePortions, locale),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 18,
            runSpacing: 6,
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
                valueColor: isShortage
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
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
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
