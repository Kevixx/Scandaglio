import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_formulas.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Interactive card analyzing a menu price against plate cost (US-404, US-405).
class PriceAnalyzerCard extends ConsumerWidget {
  const PriceAnalyzerCard({
    required this.snapshot,
    required this.menuPriceController,
    required this.onChanged,
    required this.onSaveMenuPrice,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final TextEditingController menuPriceController;
  final VoidCallback onChanged;
  final ValueChanged<Money> onSaveMenuPrice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final ws = snapshot.workspace;
    final parsedPrice = const DecimalInputParser().tryParse(
      menuPriceController.text,
    );
    final result = parsedPrice == null
        ? null
        : ref
              .watch(priceAnalyzerProvider)
              .analyze(
                costPerPortion: snapshot.cost.perPortion,
                menuPrice: Money(parsedPrice, ws.currency),
                vatRate: ws.vatRate,
              );
    final analysis = result?.valueOrNull;
    final failure = result?.failureOrNull;
    final targetFoodCost = snapshot.effectiveTargetFoodCost;
    final overTarget = analysis != null && analysis.foodCost > targetFoodCost;

    return SectionCard(
      title: l10n.pricingAnalyzerTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: menuPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => onChanged(),
                  decoration: InputDecoration(
                    labelText: l10n.pricingMenuPriceInputLabel(ws.currency),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: parsedPrice == null || !parsedPrice.isPositive
                    ? null
                    : () => onSaveMenuPrice(Money(parsedPrice, ws.currency)),
                child: Text(l10n.pricingSaveMenuPrice),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (failure != null)
            ValidationBanner(
              messages: DomainLocalizer(l10n).failureMessages(failure),
            ),
          if (analysis != null) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                KpiTile(
                  label: l10n.pricingGrossProfitLabel,
                  value: moneyFmt.format(analysis.grossProfit),
                  accentColor: p.positive,
                ),
                KpiTile(
                  label: l10n.pricingFoodCostLabel,
                  value: pctFmt.format(analysis.foodCost),
                  accentColor: overTarget ? p.danger : p.positive,
                ),
                KpiTile(
                  label: l10n.pricingMarkupLabel,
                  value: analysis.markup == null
                      ? '—'
                      : pctFmt.format(
                          analysis.markup!, // Checked non-null above.
                        ),
                ),
                KpiTile(
                  label: l10n.pricingNetPriceLabel,
                  value: moneyFmt.format(analysis.net),
                ),
                KpiTile(
                  label: l10n.pricingVatAmountLabel(
                    pctFmt.formatCompact(ws.vatRate),
                  ),
                  value: moneyFmt.format(analysis.vatAmount),
                ),
              ],
            ),
            const SizedBox(height: 10),
            MathFormulaBlock(
              equations: ScandaglioFormulas.analyzeLive(
                gross: moneyFmt.format(analysis.gross),
                vatPercent: pctFmt.formatCompact(ws.vatRate),
                net: moneyFmt.format(analysis.net),
                cost: moneyFmt.format(analysis.costPerPortion),
                profit: moneyFmt.format(analysis.grossProfit),
                foodCostPercent: pctFmt.format(analysis.foodCost),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              overTarget
                  ? l10n.pricingOverTargetWarning(
                      pctFmt.formatCompact(targetFoodCost),
                    )
                  : l10n.pricingWithinTarget(
                      pctFmt.formatCompact(targetFoodCost),
                    ),
              style: TextStyle(
                color: overTarget ? p.danger : p.positive,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
