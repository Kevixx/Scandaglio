import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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

enum _PricingMode { addPercent, foodCost }

/// Interactive calculator suggesting a selling price by adding a % on top of
/// plate cost or choosing a target food cost % (US-403, US-405).
class PriceSuggesterCard extends ConsumerStatefulWidget {
  const PriceSuggesterCard({
    required this.snapshot,
    required this.onApplyMenuPrice,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final ValueChanged<Money> onApplyMenuPrice;

  @override
  ConsumerState<PriceSuggesterCard> createState() => _PriceSuggesterCardState();
}

class _PriceSuggesterCardState extends ConsumerState<PriceSuggesterCard> {
  _PricingMode _mode = _PricingMode.addPercent;
  final TextEditingController _targetController = TextEditingController(
    text: '200',
  );

  @override
  void didUpdateWidget(covariant PriceSuggesterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_mode == _PricingMode.foodCost &&
        (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id ||
            oldWidget.snapshot.effectiveTargetFoodCost !=
                widget.snapshot.effectiveTargetFoodCost)) {
      _targetController.text = const PercentageFormatter(
        'en',
      ).formatEditable(widget.snapshot.effectiveTargetFoodCost);
    }
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final ws = widget.snapshot.workspace;
    final parsedTarget = const DecimalInputParser().tryParse(
      _targetController.text,
    );
    final targetPct = parsedTarget == null
        ? null
        : Percentage.fromPercent(parsedTarget);
    final suggester = ref.watch(priceSuggesterProvider);
    final result = targetPct == null
        ? null
        : switch (_mode) {
            _PricingMode.addPercent => suggester.fromMarkup(
              costPerPortion: widget.snapshot.cost.perPortion,
              markup: targetPct,
              vatRate: ws.vatRate,
            ),
            _PricingMode.foodCost => suggester.fromTargetFoodCost(
              costPerPortion: widget.snapshot.cost.perPortion,
              targetFoodCost: targetPct,
              vatRate: ws.vatRate,
            ),
          };
    final suggestion = result?.valueOrNull;
    final failure = result?.failureOrNull;

    return SectionCard(
      title: l10n.pricingSuggesterTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<_PricingMode>(
            segments: [
              ButtonSegment(
                value: _PricingMode.addPercent,
                label: Text(l10n.pricingModeAddPercent),
              ),
              ButtonSegment(
                value: _PricingMode.foodCost,
                label: Text(l10n.pricingModeFoodCost),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (selected) => _switchMode(selected.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: _mode == _PricingMode.addPercent
                  ? l10n.pricingAddPercentInputLabel
                  : l10n.pricingFoodCostInputLabel,
            ),
          ),
          const SizedBox(height: 12),
          if (failure != null)
            ValidationBanner(
              messages: DomainLocalizer(l10n).failureMessages(failure),
            ),
          if (suggestion != null && targetPct != null) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                KpiTile(
                  label: l10n.pricingSuggestedNet,
                  value: moneyFmt.format(suggestion.net),
                ),
                KpiTile(
                  label: l10n.pricingSuggestedGross(
                    pctFmt.formatCompact(ws.vatRate),
                  ),
                  value: moneyFmt.format(suggestion.gross),
                  accentColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            MathFormulaBlock(
              equations: _mode == _PricingMode.addPercent
                  ? ScandaglioFormulas.suggestMarkupLive(
                      cost: moneyFmt.format(widget.snapshot.cost.perPortion),
                      markupPercent: pctFmt.formatCompact(targetPct),
                      net: moneyFmt.format(suggestion.net),
                      vatPercent: pctFmt.formatCompact(ws.vatRate),
                      gross: moneyFmt.format(suggestion.gross),
                    )
                  : ScandaglioFormulas.suggestFoodCostLive(
                      cost: moneyFmt.format(widget.snapshot.cost.perPortion),
                      targetPercent: pctFmt.formatCompact(targetPct),
                      net: moneyFmt.format(suggestion.net),
                      vatPercent: pctFmt.formatCompact(ws.vatRate),
                      gross: moneyFmt.format(suggestion.gross),
                    ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                onPressed: () =>
                    widget.onApplyMenuPrice(suggestion.gross.rounded()),
                icon: const Icon(Icons.check),
                label: Text(l10n.pricingUseAsMenuPrice),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _switchMode(_PricingMode mode) {
    final defaultValue = switch (mode) {
      _PricingMode.addPercent => '200',
      _PricingMode.foodCost => const PercentageFormatter(
        'en',
      ).formatEditable(widget.snapshot.effectiveTargetFoodCost),
    };
    setState(() {
      _mode = mode;
      _targetController.text = defaultValue;
    });
  }
}
