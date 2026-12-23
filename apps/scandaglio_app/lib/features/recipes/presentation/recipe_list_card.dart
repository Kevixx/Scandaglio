import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';

/// Summary card for one recipe showing plate cost, menu price, food cost %,
/// profit per plate, and how many portions stock allows.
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
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final localizer = DomainLocalizer(l10n);
    final theme = Theme.of(context);
    final analysis = snapshot.priceAnalysis;
    final overTarget =
        analysis != null &&
        analysis.foodCost > snapshot.workspace.targetFoodCost;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          snapshot.recipe.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.costingBaseYieldLabel(
                            localizer.portions(
                              snapshot.recipe.portions,
                              locale,
                            ),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!snapshot.cost.isComplete)
                    Chip(
                      label: Text(l10n.commonNoPrice),
                      visualDensity: VisualDensity.compact,
                    ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  KpiTile(
                    label: l10n.recipesCardCostPerPlate,
                    value: moneyFmt.format(snapshot.cost.perPortion),
                    accentColor: theme.colorScheme.primary,
                  ),
                  if (analysis != null) ...[
                    KpiTile(
                      label: l10n.recipesCardMenuPrice,
                      value: moneyFmt.format(analysis.gross),
                    ),
                    KpiTile(
                      label: l10n.recipesCardProfit,
                      value: moneyFmt.format(analysis.grossProfit),
                    ),
                    KpiTile(
                      label: l10n.recipesCardFoodCost,
                      value: pctFmt.format(analysis.foodCost),
                      accentColor: overTarget
                          ? theme.colorScheme.error
                          : Colors.green.shade700,
                    ),
                  ],
                  KpiTile(
                    label: l10n.recipesCardMaxPortions,
                    value: l10n.commonPortionsCount(
                      snapshot.productionPlan.maxPortions,
                    ),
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
