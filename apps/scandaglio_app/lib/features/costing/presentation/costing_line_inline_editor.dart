import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/inline_editor_card.dart';
import 'package:scandaglio_app/shared/widgets/usable_yield_field.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// In-place inline editor expanding directly over a `CostingLineTile` inside
/// `CostingTab` to edit one ingredient's name, recipe dose, AP price, and
/// usable yield %.
class CostingLineInlineEditor extends ConsumerStatefulWidget {
  const CostingLineInlineEditor({
    required this.recipe,
    required this.line,
    required this.ingredient,
    required this.onSaved,
    required this.onCancel,
    this.onRemove,
    super.key,
  });

  final Recipe recipe;
  final LineCost line;
  final Ingredient ingredient;
  final ValueChanged<Recipe> onSaved;
  final VoidCallback onCancel;
  final Future<void> Function()? onRemove;

  @override
  ConsumerState<CostingLineInlineEditor> createState() =>
      _CostingLineInlineEditorState();
}

class _CostingLineInlineEditorState
    extends ConsumerState<CostingLineInlineEditor> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late final TextEditingController _priceAmountController;
  late final TextEditingController _yieldController;
  late Unit _quantityUnit;
  late Unit _priceUnit;
  late String _initialPriceText;
  late Unit _initialPriceUnit;
  YieldInputMode _yieldMode = YieldInputMode.percent;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ing = widget.ingredient;
    final apCost = ref.read(apUnitCostsProvider)[ing.id];
    _quantityUnit = widget.line.quantity.unit;
    _priceUnit = RecipeLineDraft.defaultPriceUnitFor(ing.dimension);
    _initialPriceUnit = _priceUnit;
    _initialPriceText = apCost == null
        ? ''
        : RecipeLineDraft.formatUnitPrice(apCost, _priceUnit);

    _nameController = TextEditingController(text: ing.name);
    _quantityController = TextEditingController(
      text: widget.line.quantity.amount.toString(),
    );
    _priceController = TextEditingController(text: _initialPriceText);
    _priceAmountController = TextEditingController(text: '1');
    _yieldController = TextEditingController(
      text: const PercentageFormatter('en').formatEditable(ing.yieldRate),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _priceAmountController.dispose();
    _yieldController.dispose();
    super.dispose();
  }

  bool get _priceEdited =>
      _priceController.text.trim() != _initialPriceText ||
      _priceAmountController.text.trim() != '1' ||
      _priceUnit != _initialPriceUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final localizer = DomainLocalizer(l10n);
    final p = AppPalette.of(context);
    final currency =
        ref.watch(workspaceProvider).asData?.value.currency ?? 'EUR';
    final hasPurchases = ref
        .watch(purchaseHistoryProvider)
        .ingredientIds
        .contains(widget.ingredient.id);
    final allowedUnits = widget.ingredient.allowedUnits;
    final parsedQty = const DecimalInputParser().tryParse(
      _quantityController.text,
    );
    final validRefQty = parsedQty != null && parsedQty.isPositive
        ? parsedQty
        : null;
    final refQtyLabel = validRefQty == null
        ? null
        : QuantityFormatter(
            locale,
            l10n,
          ).format(Quantity(validRefQty, _quantityUnit));
    final preview = _livePreview(
      currency: currency,
      locale: locale,
      l10n: l10n,
      localizer: localizer,
    );

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 10),
      child: InlineEditorCard(
        title: l10n.costingEditLineTitle,
        saving: _saving,
        subtle: true,
        onCancel: widget.onCancel,
        onSave: _submit,
        secondaryFooterActions: [
          if (widget.onRemove != null)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: p.danger),
              onPressed: _saving ? null : _handleRemove,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(l10n.commonRemove),
            ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValidationBanner(messages: _errors),
            if (_errors.isNotEmpty) const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.ingredientsNameLabel),
            ),
            const SizedBox(height: 12),
            _buildPairRow(
              first: TextField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.recipesQuantityLabel,
                ),
              ),
              second: AppSelectField<Unit>(
                label: l10n.purchasesUnitLabel,
                value: allowedUnits.contains(_quantityUnit)
                    ? _quantityUnit
                    : allowedUnits.first,
                options: [
                  for (final u in allowedUnits)
                    SelectOption(value: u, label: localizer.unit(u)),
                ],
                onChanged: _onQuantityUnitChanged,
              ),
            ),
            if (widget.recipe.portions != Decimal.one) ...[
              const SizedBox(height: 6),
              Text(
                l10n.costingEditLineBaseYieldHint(
                  localizer.portions(widget.recipe.portions, locale),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            _buildPriceRow(
              priceField: TextField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.recipesUnitPriceLabel(currency),
                ),
              ),
              amountField: TextField(
                controller: _priceAmountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.recipesPriceForLabel,
                ),
              ),
              unitField: AppSelectField<Unit>(
                label: l10n.purchasesUnitLabel,
                value: allowedUnits.contains(_priceUnit)
                    ? _priceUnit
                    : allowedUnits.first,
                options: [
                  for (final u in allowedUnits)
                    SelectOption(value: u, label: localizer.unit(u)),
                ],
                onChanged: (value) => setState(() => _priceUnit = value),
              ),
            ),
            const SizedBox(height: 12),
            UsableYieldField(
              controller: _yieldController,
              mode: _yieldMode,
              onModeChanged: (next) => _switchYieldMode(next, validRefQty),
              unit: _quantityUnit,
              referenceAmount: validRefQty,
              referenceLabel: refQtyLabel,
              textInputAction: TextInputAction.done,
              onChanged: () => setState(() {}),
              onSubmitted: _submit,
            ),
            if (preview != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsetsDirectional.all(12),
                decoration: BoxDecoration(
                  color: p.accentSoft.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.accent.withValues(alpha: 0.3)),
                ),
                child: Text(
                  preview,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.accent,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
            if (hasPurchases && _priceEdited) ...[
              const SizedBox(height: 10),
              Text(
                l10n.costingEditLinePurchasePriceNote,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPairRow({required Widget first, required Widget second}) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(
            context,
          ).scale(1).clamp(1.0, 3.0);
          if (constraints.maxWidth / textScale < 260) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [first, const SizedBox(height: 12), second],
            );
          }
          return Row(
            children: [
              Expanded(flex: 3, child: first),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: second),
            ],
          );
        },
      );

  Widget _buildPriceRow({
    required Widget priceField,
    required Widget amountField,
    required Widget unitField,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(
        context,
      ).scale(1).clamp(1.0, 3.0);
      if (constraints.maxWidth / textScale < 280) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            priceField,
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: amountField),
                const SizedBox(width: 10),
                Expanded(child: unitField),
              ],
            ),
          ],
        );
      }
      return Row(
        children: [
          Expanded(flex: 3, child: priceField),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: amountField),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: unitField),
        ],
      );
    },
  );

  void _onQuantityUnitChanged(Unit nextUnit) {
    final prevUnit = _quantityUnit;
    setState(() {
      if (_yieldMode == YieldInputMode.unit && prevUnit != nextUnit) {
        final oldAmount = const DecimalInputParser().tryParse(
          _yieldController.text,
        );
        if (prevUnit.dimension == nextUnit.dimension &&
            oldAmount != null &&
            oldAmount.isPositive) {
          final converted = Quantity(oldAmount, prevUnit).convertTo(nextUnit);
          _yieldController.text = UsableYieldField.formatEditableAmount(
            converted.amount,
          );
        } else {
          final prevRef = const DecimalInputParser().tryParse(
            _quantityController.text,
          );
          _yieldController.text = UsableYieldField.convertOnModeSwitch(
            rawText: _yieldController.text,
            from: YieldInputMode.unit,
            to: YieldInputMode.percent,
            referenceAmount: prevRef,
          );
          _yieldMode = YieldInputMode.percent;
        }
      }
      _quantityUnit = nextUnit;
    });
  }

  void _switchYieldMode(YieldInputMode next, Decimal? refQty) {
    if (next == _yieldMode) return;
    setState(() {
      _yieldController.text = UsableYieldField.convertOnModeSwitch(
        rawText: _yieldController.text,
        from: _yieldMode,
        to: next,
        referenceAmount: refQty,
      );
      _yieldMode = next;
    });
  }

  String? _livePreview({
    required String currency,
    required String locale,
    required AppLocalizations l10n,
    required DomainLocalizer localizer,
  }) {
    const parser = DecimalInputParser();
    final qty = parser.tryParse(_quantityController.text);
    final price = parser.tryParse(_priceController.text);
    if (qty == null || !qty.isPositive) return null;
    if (price == null || price.isNegative) return null;
    final yieldResult = UsableYieldField.resolveYield(
      rawText: _yieldController.text,
      mode: _yieldMode,
      referenceAmount: qty,
    );
    final yieldRate = yieldResult?.valueOrNull;
    if (yieldRate == null) return null;

    final src = widget.ingredient;
    final ing = Ingredient(
      id: src.id,
      workspaceId: src.workspaceId,
      name: src.name,
      category: src.category,
      dimension: src.dimension,
      yieldRate: yieldRate,
      defaultUnitCost: src.defaultUnitCost,
      densityGPerMl: src.densityGPerMl,
      gramsPerPiece: src.gramsPerPiece,
      createdAt: src.createdAt,
      updatedAt: src.updatedAt,
    );
    final rawAmount = _priceAmountController.text.trim();
    final priceAmount = rawAmount.isEmpty
        ? Decimal.one
        : parser.tryParse(rawAmount);
    if (priceAmount == null || !priceAmount.isPositive) return null;

    final apBase = const UnitPriceCalculator().toBaseUnitCostFromAmount(
      price: Money(price, currency),
      amount: priceAmount,
      unit: _priceUnit,
      ingredient: ing,
    );
    if (apBase == null || !ing.acceptsUnit(_quantityUnit)) return null;
    final epBase = ing.edibleUnitCost(apBase);
    final quantity = Quantity(qty, _quantityUnit);
    final lineCost = epBase * ing.toBaseQuantity(quantity).amount;

    final moneyFmt = MoneyFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final unitFmt = moneyFmt.formatUnitCost(epBase, ing.dimension);
    final formula = l10n.costingLineFormula(
      qtyFmt.format(quantity),
      unitFmt.price,
      localizer.unit(unitFmt.displayUnit),
    );
    return '$formula = ${moneyFmt.format(lineCost)}';
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    const parser = DecimalInputParser();
    final qty = parser.tryParse(_quantityController.text);
    if (qty == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }
    final yieldResolved = UsableYieldField.resolveYield(
      rawText: _yieldController.text,
      mode: _yieldMode,
      referenceAmount: qty,
    );
    if (yieldResolved == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }
    final Percentage yieldRate;
    switch (yieldResolved) {
      case Ok<Percentage>(:final value):
        yieldRate = value;
      case Err<Percentage>(:final failure):
        final message = _yieldMode == YieldInputMode.unit && qty.isPositive
            ? l10n.ingredientsYieldAmountExceedsError(
                QuantityFormatter(
                  locale,
                  l10n,
                ).format(Quantity(qty, _quantityUnit)),
              )
            : DomainLocalizer(l10n).failureMessages(failure).first;
        setState(() => _errors = [message]);
        return;
    }

    final workspace = await ref.read(workspaceProvider.future);
    Money? unitPrice;
    Decimal? priceAmount;
    if (_priceController.text.trim().isNotEmpty) {
      final parsedPrice = parser.tryParse(_priceController.text);
      if (parsedPrice == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      unitPrice = Money(parsedPrice, workspace.currency);
      final rawAmount = _priceAmountController.text.trim();
      if (rawAmount.isNotEmpty) {
        priceAmount = parser.tryParse(rawAmount);
        if (priceAmount == null) {
          setState(() => _errors = [l10n.validationInvalidNumber]);
          return;
        }
      }
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final purchases = await ref.read(purchasesProvider.future);

    final result = await ref.read(updateRecipeLineAndIngredientProvider)(
      recipe: widget.recipe,
      recipeLineId: widget.line.recipeLineId,
      ingredient: widget.ingredient,
      ingredientsById: ingredientsById,
      purchases: purchases,
      currency: workspace.currency,
      name: _nameController.text,
      quantity: Quantity(qty, _quantityUnit),
      yieldRate: yieldRate,
      unitPrice: unitPrice,
      priceAmount: priceAmount,
      priceUnit: _priceUnit,
      priceChanged: _priceEdited,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Recipe>(:final value):
        widget.onSaved(value);
      case Err<Recipe>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }

  Future<void> _handleRemove() async {
    final onRemove = widget.onRemove;
    if (onRemove == null) return;
    setState(() => _saving = true);
    await onRemove();
    if (!mounted) return;
    setState(() => _saving = false);
  }
}
