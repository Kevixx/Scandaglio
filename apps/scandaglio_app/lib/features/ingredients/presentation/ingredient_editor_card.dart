import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/inline_editor_card.dart';
import 'package:scandaglio_app/shared/widgets/usable_yield_field.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// In-place inline editor card for creating or editing an [Ingredient]:
/// Name, Measurement type, and optional direct Price up front; trim yield %,
/// category, and unit conversions tucked inside an expandable Advanced panel.
class IngredientEditorCard extends ConsumerStatefulWidget {
  const IngredientEditorCard({
    required this.onSaved,
    required this.onCancel,
    this.initial,
    this.subtle = false,
    super.key,
  });

  final Ingredient? initial;
  final ValueChanged<Ingredient> onSaved;
  final VoidCallback onCancel;
  final bool subtle;

  @override
  ConsumerState<IngredientEditorCard> createState() =>
      _IngredientEditorCardState();
}

class _IngredientEditorCardState extends ConsumerState<IngredientEditorCard> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _priceAmountController;
  late final TextEditingController _categoryController;
  late final TextEditingController _yieldController;
  late final TextEditingController _densityController;
  late final TextEditingController _gramsPerPieceController;
  late Dimension _dimension;
  late Unit _priceUnit;
  late bool _advancedExpanded;
  YieldInputMode _yieldMode = YieldInputMode.percent;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _dimension = initial?.dimension ?? Dimension.mass;
    _priceUnit = _defaultPriceUnit(_dimension);
    _nameController = TextEditingController(text: initial?.name ?? '');
    _priceController = TextEditingController(
      text: _initialPriceText(initial?.defaultUnitCost, _priceUnit),
    );
    _priceAmountController = TextEditingController(text: '1');
    _categoryController = TextEditingController(text: initial?.category ?? '');
    _yieldController = TextEditingController(
      text: initial == null
          ? '100'
          : const PercentageFormatter('en').formatEditable(initial.yieldRate),
    );
    _densityController = TextEditingController(
      text: initial?.densityGPerMl?.toString() ?? '',
    );
    _gramsPerPieceController = TextEditingController(
      text: initial?.gramsPerPiece?.toString() ?? '',
    );
    _advancedExpanded =
        initial != null &&
        (initial.category.isNotEmpty ||
            initial.yieldRate != Percentage.hundred ||
            initial.densityGPerMl != null ||
            initial.gramsPerPiece != null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _priceAmountController.dispose();
    _categoryController.dispose();
    _yieldController.dispose();
    _densityController.dispose();
    _gramsPerPieceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final localizer = DomainLocalizer(l10n);
    final p = AppPalette.of(context);
    final currency =
        ref.watch(workspaceProvider).asData?.value.currency ?? 'EUR';
    final isEdit = widget.initial != null;

    return InlineEditorCard(
      title: isEdit
          ? l10n.ingredientsFormEditTitle
          : l10n.ingredientsFormNewTitle,
      saving: _saving,
      subtle: widget.subtle,
      onCancel: widget.onCancel,
      onSave: _submit,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValidationBanner(messages: _errors),
          if (_errors.isNotEmpty) const SizedBox(height: 12),
          TextField(
            controller: _nameController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.ingredientsNameLabel),
          ),
          const SizedBox(height: 12),
          AppSelectField<Dimension>(
            label: l10n.ingredientsDimensionLabel,
            value: _dimension,
            options: [
              for (final dim in Dimension.values)
                SelectOption(value: dim, label: localizer.dimension(dim)),
            ],
            onChanged: (value) => _updatePriceUnit(
              _defaultPriceUnit(value),
              nextDimension: value,
            ),
          ),
          const SizedBox(height: 12),
          _buildPriceRow(l10n, localizer, currency),
          const SizedBox(height: 14),
          _buildAdvancedPanel(context, l10n, p),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    AppLocalizations l10n,
    DomainLocalizer localizer,
    String currency,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(
        context,
      ).scale(1).clamp(1.0, 3.0);
      final priceField = TextField(
        controller: _priceController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: l10n.ingredientsDirectPriceLabel(currency),
        ),
      );
      final amountField = TextField(
        controller: _priceAmountController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(labelText: l10n.recipesPriceForLabel),
      );
      final unitField = AppSelectField<Unit>(
        label: l10n.purchasesUnitLabel,
        value: _priceUnit,
        options: [
          for (final unit in _dimension.units)
            SelectOption(value: unit, label: localizer.unit(unit)),
        ],
        onChanged: _updatePriceUnit,
      );
      if (constraints.maxWidth / textScale < 360) {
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
          Expanded(flex: 4, child: priceField),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: amountField),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: unitField),
        ],
      );
    },
  );

  Widget _buildAdvancedPanel(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p,
  ) => Material(
    color: widget.subtle ? p.surface : p.surfaceSubtle,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: p.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: _advancedExpanded,
        onExpansionChanged: (v) => setState(() => _advancedExpanded = v),
        tilePadding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
        title: Text(
          l10n.ingredientsAdvancedToggle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        children: [
          const SizedBox(height: 6),
          TextField(
            controller: _categoryController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.ingredientsCategoryLabel,
            ),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final locale = Localizations.localeOf(context).toLanguageTag();
              final refInfo = const YieldCalculator().referenceForUnit(
                _priceUnit,
              );
              final refLabel = QuantityFormatter(
                locale,
                l10n,
              ).format(Quantity(Decimal.one, _priceUnit));
              return UsableYieldField(
                controller: _yieldController,
                mode: _yieldMode,
                onModeChanged: (next) =>
                    _switchYieldMode(next, refInfo.referenceAmount),
                unit: refInfo.unit,
                referenceAmount: refInfo.referenceAmount,
                referenceLabel: refLabel,
                onChanged: () => setState(() {}),
              );
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _densityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.ingredientsDensityLabel,
              helperText: l10n.ingredientsDensityHelper,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _gramsPerPieceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.ingredientsGramsPerPieceLabel,
              helperText: l10n.ingredientsGramsPerPieceHelper,
              helperMaxLines: 3,
            ),
          ),
        ],
      ),
    ),
  );

  void _updatePriceUnit(Unit nextUnit, {Dimension? nextDimension}) {
    final oldRef = const YieldCalculator().referenceForUnit(_priceUnit);
    final newRef = const YieldCalculator().referenceForUnit(nextUnit);
    setState(() {
      if (_yieldMode == YieldInputMode.unit) {
        final pctText = UsableYieldField.convertOnModeSwitch(
          rawText: _yieldController.text,
          from: YieldInputMode.unit,
          to: YieldInputMode.percent,
          referenceAmount: oldRef.referenceAmount,
        );
        _yieldController.text = UsableYieldField.convertOnModeSwitch(
          rawText: pctText,
          from: YieldInputMode.percent,
          to: YieldInputMode.unit,
          referenceAmount: newRef.referenceAmount,
        );
      }
      if (nextDimension != null) _dimension = nextDimension;
      _priceUnit = nextUnit;
    });
  }

  void _switchYieldMode(YieldInputMode next, Decimal refAmount) {
    if (next == _yieldMode) return;
    setState(() {
      _yieldController.text = UsableYieldField.convertOnModeSwitch(
        rawText: _yieldController.text,
        from: _yieldMode,
        to: next,
        referenceAmount: refAmount,
      );
      _yieldMode = next;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    const parser = DecimalInputParser();
    final refInfo = const YieldCalculator().referenceForUnit(_priceUnit);
    final yieldResolved = UsableYieldField.resolveYield(
      rawText: _yieldController.text,
      mode: _yieldMode,
      referenceAmount: refInfo.referenceAmount,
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
        final message = _yieldMode == YieldInputMode.unit
            ? l10n.ingredientsYieldAmountExceedsError(
                QuantityFormatter(
                  locale,
                  l10n,
                ).format(Quantity(Decimal.one, _priceUnit)),
              )
            : DomainLocalizer(l10n).failureMessages(failure).first;
        setState(() => _errors = [message]);
        return;
    }

    final workspace = await ref.read(workspaceProvider.future);
    Money? defaultUnitCost;
    if (_priceController.text.trim().isNotEmpty) {
      final parsedPrice = parser.tryParse(_priceController.text);
      if (parsedPrice == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      final rawAmount = _priceAmountController.text.trim();
      final priceAmount = rawAmount.isEmpty
          ? Decimal.one
          : parser.tryParse(rawAmount);
      if (priceAmount == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      if (!priceAmount.isPositive) {
        setState(
          () => _errors = DomainLocalizer(l10n).failureMessages(
            const ValidationFailure([ValidationCode.quantityNotPositive]),
          ),
        );
        return;
      }
      defaultUnitCost = const UnitPriceCalculator().toBaseUnitCostFromAmount(
        price: Money(parsedPrice, workspace.currency),
        amount: priceAmount,
        unit: _priceUnit,
      );
    }

    Decimal? densityGPerMl;
    if (_densityController.text.trim().isNotEmpty) {
      densityGPerMl = parser.tryParse(_densityController.text);
      if (densityGPerMl == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
    }

    Decimal? gramsPerPiece;
    if (_gramsPerPieceController.text.trim().isNotEmpty) {
      gramsPerPiece = parser.tryParse(_gramsPerPieceController.text);
      if (gramsPerPiece == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final result = await ref.read(saveIngredientProvider)(
      id: widget.initial?.id,
      workspaceId: workspace.id,
      name: _nameController.text,
      category: _categoryController.text,
      dimension: _dimension,
      yieldRate: yieldRate,
      defaultUnitCost: defaultUnitCost,
      currency: workspace.currency,
      densityGPerMl: densityGPerMl,
      gramsPerPiece: gramsPerPiece,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Ingredient>(:final value):
        widget.onSaved(value);
      case Err<Ingredient>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }

  static Unit _defaultPriceUnit(Dimension dimension) => switch (dimension) {
    Dimension.mass => Unit.kilogram,
    Dimension.volume => Unit.litre,
    Dimension.count => Unit.piece,
  };

  static String _initialPriceText(Money? baseUnitCost, Unit displayUnit) {
    if (baseUnitCost == null) return '';
    final scaled = (baseUnitCost * displayUnit.factorToBase).amount.round(
      scale: 2,
    );
    return scaled.toStringAsFixed(2);
  }
}
