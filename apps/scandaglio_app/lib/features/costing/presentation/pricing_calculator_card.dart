import 'package:decimal/decimal.dart';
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

enum _PricingDriver { menuPrice, foodCost }

/// Unified two-way pricing calculator linking Menu price (incl. VAT) and
/// Food cost % live in both directions (US-403, US-404, US-405).
class PricingCalculatorCard extends ConsumerStatefulWidget {
  const PricingCalculatorCard({
    required this.snapshot,
    required this.onSaveMenuPrice,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final Future<void> Function(Money price) onSaveMenuPrice;

  @override
  ConsumerState<PricingCalculatorCard> createState() =>
      _PricingCalculatorCardState();
}

class _PricingCalculatorCardState extends ConsumerState<PricingCalculatorCard> {
  static const List<int> _presetPercents = [20, 25, 28, 30, 35];

  final _menuPriceController = TextEditingController();
  final _foodCostController = TextEditingController();
  _PricingDriver _driver = _PricingDriver.menuPrice;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _seedFromSnapshot(widget.snapshot);
  }

  @override
  void didUpdateWidget(covariant PricingCalculatorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final recipeChanged =
        oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id;
    final menuPriceChanged =
        oldWidget.snapshot.recipe.menuPrice != widget.snapshot.recipe.menuPrice;
    final costChanged =
        oldWidget.snapshot.cost.perPortion != widget.snapshot.cost.perPortion;
    final vatChanged =
        oldWidget.snapshot.workspace.vatRate !=
        widget.snapshot.workspace.vatRate;

    if (recipeChanged || menuPriceChanged) {
      _seedFromSnapshot(widget.snapshot);
    } else if (costChanged || vatChanged) {
      _recomputeLinkedField();
    }
  }

  @override
  void dispose() {
    _menuPriceController.dispose();
    _foodCostController.dispose();
    super.dispose();
  }

  void _seedFromSnapshot(RecipeSnapshot snapshot) {
    final savedMenu = snapshot.recipe.menuPrice;
    if (savedMenu != null && savedMenu.amount.isPositive) {
      _driver = _PricingDriver.menuPrice;
      _menuPriceController.text = _editableMoney(savedMenu);
      final analyzed = const PriceAnalyzer().analyze(
        costPerPortion: snapshot.cost.perPortion,
        menuPrice: savedMenu,
        vatRate: snapshot.workspace.vatRate,
      );
      final analysis = analyzed.valueOrNull;
      _foodCostController.text = analysis == null
          ? ''
          : _editablePercent(analysis.foodCost);
      return;
    }

    _driver = _PricingDriver.foodCost;
    final target = snapshot.effectiveTargetFoodCost;
    _foodCostController.text = _editablePercent(target);
    final suggested = const PriceSuggester().fromTargetFoodCost(
      costPerPortion: snapshot.cost.perPortion,
      targetFoodCost: target,
      vatRate: snapshot.workspace.vatRate,
    );
    final price = suggested.valueOrNull;
    _menuPriceController.text = price == null
        ? ''
        : _editableMoney(price.gross);
  }

  void _recomputeLinkedField() {
    if (_driver == _PricingDriver.menuPrice) {
      _onMenuPriceChanged(_menuPriceController.text, notify: false);
    } else {
      _onFoodCostChanged(_foodCostController.text, notify: false);
    }
  }

  void _onMenuPriceChanged(String raw, {bool notify = true}) {
    _driver = _PricingDriver.menuPrice;
    final parsed = const DecimalInputParser().tryParse(raw);
    if (parsed == null || !parsed.isPositive) {
      _foodCostController.text = '';
    } else {
      final result = ref
          .read(priceAnalyzerProvider)
          .analyze(
            costPerPortion: widget.snapshot.cost.perPortion,
            menuPrice: Money(parsed, widget.snapshot.workspace.currency),
            vatRate: widget.snapshot.workspace.vatRate,
          );
      final analysis = result.valueOrNull;
      _foodCostController.text = analysis == null
          ? ''
          : _editablePercent(analysis.foodCost);
    }
    if (notify) setState(() {});
  }

  void _onFoodCostChanged(String raw, {bool notify = true}) {
    _driver = _PricingDriver.foodCost;
    final parsed = const DecimalInputParser().tryParse(raw);
    if (parsed == null || !parsed.isPositive) {
      _menuPriceController.text = '';
    } else {
      final result = ref
          .read(priceSuggesterProvider)
          .fromTargetFoodCost(
            costPerPortion: widget.snapshot.cost.perPortion,
            targetFoodCost: Percentage.fromPercent(parsed),
            vatRate: widget.snapshot.workspace.vatRate,
          );
      final suggestion = result.valueOrNull;
      _menuPriceController.text = suggestion == null
          ? ''
          : _editableMoney(suggestion.gross);
    }
    if (notify) setState(() {});
  }

  void _applyFoodCostPreset(Decimal percentValue) {
    final text = percentValue == percentValue.truncate()
        ? percentValue.truncate().toString()
        : percentValue.toString();
    _foodCostController.text = text;
    _onFoodCostChanged(text);
  }

  String _editableMoney(Money money) =>
      money.rounded().amount.toStringAsFixed(2);

  String _editablePercent(Percentage pct) {
    final rounded = pct.percent.round(scale: 1);
    return rounded == rounded.truncate()
        ? rounded.truncate().toString()
        : rounded.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final ws = widget.snapshot.workspace;
    final costPerPortion = widget.snapshot.cost.perPortion;
    final targetFoodCost = widget.snapshot.effectiveTargetFoodCost;

    final eval = _evaluateLive(ws: ws, costPerPortion: costPerPortion);
    final gross = eval.gross;
    final net = eval.net;
    final vatAmount = eval.vatAmount;
    final profit = eval.profit;
    final foodCost = eval.foodCost;
    final failure = eval.failure;
    final hasResult =
        gross != null &&
        net != null &&
        vatAmount != null &&
        profit != null &&
        foodCost != null;
    final overTarget = foodCost != null && foodCost > targetFoodCost;

    return SectionCard(
      title: l10n.pricingCalculatorTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.pricingCalculatorSubtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 14),
          _buildInterconnectedInputs(context, l10n, ws.currency, p),
          const SizedBox(height: 12),
          _buildQuickChips(pctFmt, eval.parsedFoodCostPercent),
          if (failure != null) ...[
            const SizedBox(height: 12),
            ValidationBanner(
              messages: DomainLocalizer(l10n).failureMessages(failure),
            ),
          ],
          if (hasResult) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                KpiTile(
                  label: l10n.pricingGrossProfitLabel,
                  value: moneyFmt.format(profit),
                  accentColor: profit.amount >= Decimal.zero
                      ? p.positive
                      : p.danger,
                ),
                KpiTile(
                  label: l10n.pricingFoodCostLabel,
                  value: pctFmt.format(foodCost),
                  accentColor: overTarget ? p.danger : p.positive,
                ),
                KpiTile(
                  label: l10n.pricingNetPriceLabel,
                  value: moneyFmt.format(net),
                ),
                KpiTile(
                  label: l10n.pricingVatAmountLabel(
                    pctFmt.formatCompact(ws.vatRate),
                  ),
                  value: moneyFmt.format(vatAmount),
                ),
              ],
            ),
            const SizedBox(height: 12),
            MathFormulaBlock(
              equations: _driver == _PricingDriver.foodCost
                  ? ScandaglioFormulas.suggestFoodCostLive(
                      cost: moneyFmt.format(costPerPortion),
                      targetPercent: pctFmt.formatCompact(foodCost),
                      net: moneyFmt.format(net),
                      vatPercent: pctFmt.formatCompact(ws.vatRate),
                      gross: moneyFmt.format(gross),
                    )
                  : ScandaglioFormulas.analyzeLive(
                      gross: moneyFmt.format(gross),
                      vatPercent: pctFmt.formatCompact(ws.vatRate),
                      net: moneyFmt.format(net),
                      cost: moneyFmt.format(costPerPortion),
                      profit: moneyFmt.format(profit),
                      foodCostPercent: pctFmt.format(foodCost),
                    ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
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
                FilledButton.icon(
                  onPressed: _saving ? null : () => _savePrice(gross.rounded()),
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check, size: 18),
                  label: Text(l10n.pricingSaveMenuPrice),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInterconnectedInputs(
    BuildContext context,
    AppLocalizations l10n,
    String currency,
    AppPalette p,
  ) {
    final menuField = TextField(
      controller: _menuPriceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: _onMenuPriceChanged,
      decoration: InputDecoration(
        labelText: l10n.pricingMenuPriceInputLabel(currency),
      ),
    );
    final foodCostField = TextField(
      controller: _foodCostController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: _onFoodCostChanged,
      decoration: InputDecoration(
        labelText: l10n.pricingFoodCostFieldLabel,
        suffixText: '%',
      ),
    );
    final linkBadge = Tooltip(
      message: l10n.pricingLinkedTooltip,
      child: Container(
        width: 34,
        height: 34,
        alignment: AlignmentDirectional.center,
        decoration: BoxDecoration(
          color: p.accentSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: p.accent.withValues(alpha: 0.35)),
        ),
        child: Icon(Icons.swap_horiz_rounded, size: 18, color: p.accent),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 500) {
          return Row(
            children: [
              Expanded(child: menuField),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
                child: linkBadge,
              ),
              Expanded(child: foodCostField),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            menuField,
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
              child: Center(
                child: Tooltip(
                  message: l10n.pricingLinkedTooltip,
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: AlignmentDirectional.center,
                    decoration: BoxDecoration(
                      color: p.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: p.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      Icons.swap_vert_rounded,
                      size: 18,
                      color: p.accent,
                    ),
                  ),
                ),
              ),
            ),
            foodCostField,
          ],
        );
      },
    );
  }

  Widget _buildQuickChips(
    PercentageFormatter pctFmt,
    Decimal? currentPercent,
  ) {
    final targetPct = widget.snapshot.effectiveTargetFoodCost.percent.round(
      scale: 1,
    );
    final values = <Decimal>[
      for (final preset in _presetPercents) Decimal.fromInt(preset),
    ];
    if (!values.contains(targetPct)) {
      values
        ..add(targetPct)
        ..sort();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(pctFmt.formatCompact(Percentage.fromPercent(value))),
            selected:
                currentPercent != null &&
                currentPercent.round(scale: 1) == value,
            onSelected: _saving ? null : (_) => _applyFoodCostPreset(value),
          ),
      ],
    );
  }

  _LivePricingEval _evaluateLive({
    required Workspace ws,
    required Money costPerPortion,
  }) {
    if (_driver == _PricingDriver.foodCost) {
      final parsedPct = const DecimalInputParser().tryParse(
        _foodCostController.text,
      );
      if (parsedPct == null) return const _LivePricingEval();
      final targetPct = Percentage.fromPercent(parsedPct);
      final result = ref
          .watch(priceSuggesterProvider)
          .fromTargetFoodCost(
            costPerPortion: costPerPortion,
            targetFoodCost: targetPct,
            vatRate: ws.vatRate,
          );
      final suggestion = result.valueOrNull;
      if (suggestion == null) {
        return _LivePricingEval(
          parsedFoodCostPercent: parsedPct,
          failure: result.failureOrNull,
        );
      }
      return _LivePricingEval(
        parsedFoodCostPercent: parsedPct,
        gross: suggestion.gross,
        net: suggestion.net,
        vatAmount: suggestion.gross - suggestion.net,
        profit: suggestion.net - costPerPortion,
        foodCost: targetPct,
      );
    }

    final parsedPrice = const DecimalInputParser().tryParse(
      _menuPriceController.text,
    );
    if (parsedPrice == null) return const _LivePricingEval();
    final result = ref
        .watch(priceAnalyzerProvider)
        .analyze(
          costPerPortion: costPerPortion,
          menuPrice: Money(parsedPrice, ws.currency),
          vatRate: ws.vatRate,
        );
    final analysis = result.valueOrNull;
    if (analysis == null) {
      return _LivePricingEval(failure: result.failureOrNull);
    }
    return _LivePricingEval(
      parsedFoodCostPercent: analysis.foodCost.percent,
      gross: analysis.gross,
      net: analysis.net,
      vatAmount: analysis.vatAmount,
      profit: analysis.grossProfit,
      foodCost: analysis.foodCost,
    );
  }

  Future<void> _savePrice(Money price) async {
    setState(() => _saving = true);
    await widget.onSaveMenuPrice(price);
    if (!mounted) return;
    setState(() => _saving = false);
  }
}

final class _LivePricingEval {
  const _LivePricingEval({
    this.parsedFoodCostPercent,
    this.gross,
    this.net,
    this.vatAmount,
    this.profit,
    this.foodCost,
    this.failure,
  });

  final Decimal? parsedFoodCostPercent;
  final Money? gross;
  final Money? net;
  final Money? vatAmount;
  final Money? profit;
  final Percentage? foodCost;
  final Failure? failure;
}
