import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Live Qubi-style food cost preview strip inside the Recipe Calculator,
/// updating plate cost, suggested menu price, food cost %, and profit on
/// every keystroke using exact `Decimal` domain calculators.
class RecipeLivePreviewBar extends StatelessWidget {
  const RecipeLivePreviewBar({
    required this.drafts,
    required this.ingredients,
    required this.workspace,
    required this.portionsText,
    required this.qFactorText,
    required this.targetFoodCostText,
    required this.menuPriceText,
    super.key,
  });

  final List<RecipeLineDraft> drafts;
  final List<Ingredient> ingredients;
  final Workspace workspace;
  final String portionsText;
  final String qFactorText;
  final String targetFoodCostText;
  final String menuPriceText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    const parser = DecimalInputParser();

    final portions = parser.tryParse(portionsText);
    final effectivePortions = (portions != null && portions >= Decimal.one)
        ? portions
        : Decimal.one;
    final parsedQ = parser.tryParse(qFactorText);
    final qFactor = (parsedQ != null && !parsedQ.isNegative)
        ? Percentage.fromPercent(parsedQ)
        : workspace.defaultQFactor;
    final parsedTarget = parser.tryParse(targetFoodCostText);
    final targetFc =
        (parsedTarget != null &&
            parsedTarget.isPositive &&
            parsedTarget < Decimal.fromInt(100))
        ? Percentage.fromPercent(parsedTarget)
        : workspace.targetFoodCost;

    final subtotal = _computeSubtotal();
    final total = subtotal * (Decimal.one + qFactor.fraction);
    final perPortion = total.dividedBy(effectivePortions);

    final suggested = const PriceSuggester()
        .fromTargetFoodCost(
          costPerPortion: perPortion,
          targetFoodCost: targetFc,
          vatRate: workspace.vatRate,
        )
        .valueOrNull;

    final parsedMenu = parser.tryParse(menuPriceText);
    final analysis = (parsedMenu != null && parsedMenu.isPositive)
        ? const PriceAnalyzer()
              .analyze(
                costPerPortion: perPortion,
                menuPrice: Money(parsedMenu, workspace.currency),
                vatRate: workspace.vatRate,
              )
              .valueOrNull
        : null;
    final overTarget = analysis != null && analysis.foodCost > targetFc;

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: p.accentSoft.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.recipesLiveSummaryTitle,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: p.accent,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              KpiTile(
                label: l10n.recipesCardCostPerPlate,
                value: moneyFmt.format(perPortion),
                accentColor: p.accent,
              ),
              if (suggested != null)
                KpiTile(
                  label: l10n.recipesSuggestedMenuLabel(
                    pctFmt.formatCompact(targetFc),
                  ),
                  value: moneyFmt.format(suggested.gross),
                ),
              if (analysis != null) ...[
                KpiTile(
                  label: l10n.recipesCardFoodCost,
                  value: pctFmt.format(analysis.foodCost),
                  accentColor: overTarget ? p.danger : p.positive,
                ),
                KpiTile(
                  label: l10n.recipesCardProfit,
                  value: moneyFmt.format(analysis.grossProfit),
                  accentColor: p.positive,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Money _computeSubtotal() {
    const parser = DecimalInputParser();
    final byLower = {
      for (final ing in ingredients) ing.name.trim().toLowerCase(): ing,
    };
    final byId = {for (final ing in ingredients) ing.id: ing};

    var subtotal = Money.zero(workspace.currency);
    for (final draft in drafts) {
      final qty = parser.tryParse(draft.quantityController.text);
      final price = parser.tryParse(draft.unitPriceController.text);
      if (qty == null || !qty.isPositive) continue;
      if (price == null || price.isNegative) continue;

      final matched =
          (draft.ingredientId != null ? byId[draft.ingredientId] : null) ??
          byLower[draft.nameController.text.trim().toLowerCase()];
      final quantity = Quantity(qty, draft.unit);
      final unitPriceMoney = Money(price, workspace.currency);

      if (matched != null &&
          matched.acceptsUnit(draft.unit) &&
          matched.acceptsUnit(draft.priceUnit)) {
        final onePriceUnitBase = matched.toBaseQuantity(
          Quantity(Decimal.one, draft.priceUnit),
        );
        final apBaseCost = unitPriceMoney.dividedBy(onePriceUnitBase.amount);
        final epBaseCost = matched.edibleUnitCost(apBaseCost);
        subtotal =
            subtotal + (epBaseCost * matched.toBaseQuantity(quantity).amount);
      } else if (draft.unit.dimension == draft.priceUnit.dimension) {
        final baseCost = unitPriceMoney.dividedBy(draft.priceUnit.factorToBase);
        subtotal = subtotal + (baseCost * quantity.baseAmount);
      }
    }
    return subtotal;
  }
}
