import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';

/// Clean editorial summary card for one recipe: dish title + hero plate cost
/// on top, key profit/food-cost/stock readouts in a calm footer bar.
class RecipeListCard extends StatelessWidget {
  const RecipeListCard({
    required this.snapshot,
    required this.onTap,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final localizer = DomainLocalizer(l10n);
    final analysis = snapshot.priceAnalysis;
    final overTarget =
        analysis != null &&
        analysis.foodCost > snapshot.effectiveTargetFoodCost;
    final maxPortions = snapshot.productionPlan.maxPortions;

    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(
                    context,
                  ).scale(1).clamp(1.0, 3.0);
                  final stacked = constraints.maxWidth / textScale < 340;
                  final priceBlock = Column(
                    crossAxisAlignment: stacked
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.recipesCardCostPerPlate,
                        style: theme.textTheme.labelSmall,
                      ),
                      Text(
                        moneyFmt.format(snapshot.cost.perPortion),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: p.accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  );
                  return ResponsiveHeader(
                    stackBelow: 340,
                    verticalGap: 10,
                    rowCrossAxisAlignment: CrossAxisAlignment.start,
                    leading: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snapshot.recipe.name,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.costingBaseYieldLabel(
                            localizer.portions(
                              snapshot.recipe.portions,
                              locale,
                            ),
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: priceBlock,
                  );
                },
              ),
              const SizedBox(height: 14),
              Divider(color: p.border),
              const SizedBox(height: 12),
              Wrap(
                spacing: 20,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!snapshot.cost.isComplete)
                    StatusPill(
                      label: l10n.commonNoPrice,
                      tone: PillTone.warning,
                      icon: Icons.warning_amber_rounded,
                    ),
                  if (analysis != null) ...[
                    _MetricPair(
                      label: l10n.recipesCardMenuPrice,
                      value: moneyFmt.format(analysis.gross),
                    ),
                    _MetricPair(
                      label: l10n.recipesCardProfit,
                      value: moneyFmt.format(analysis.grossProfit),
                      valueColor: p.positive,
                    ),
                    StatusPill(
                      label:
                          '${l10n.recipesCardFoodCost} '
                          '${pctFmt.format(analysis.foodCost)}',
                      tone: overTarget ? PillTone.danger : PillTone.positive,
                    ),
                  ],
                  if (snapshot.hasCustomTargetFoodCost)
                    StatusPill(
                      label: l10n.recipesCardTargetBadge(
                        pctFmt.formatCompact(snapshot.effectiveTargetFoodCost),
                      ),
                      tone: PillTone.accent,
                    ),
                  if (snapshot.hasTrackedStock)
                    StatusPill(
                      label:
                          '${l10n.recipesCardMaxPortions}: '
                          '${l10n.commonPortionsCount(maxPortions)}',
                      tone: maxPortions == 0
                          ? PillTone.warning
                          : PillTone.neutral,
                      icon: Icons.inventory_2_outlined,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricPair extends StatelessWidget {
  const _MetricPair({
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
          style: theme.textTheme.titleSmall?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
