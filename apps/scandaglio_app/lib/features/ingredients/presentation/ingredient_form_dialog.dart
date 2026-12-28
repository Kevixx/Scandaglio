import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Opens a modal dialog to create or edit an [Ingredient]. Returns the saved
/// [Ingredient] or `null` when cancelled.
Future<Ingredient?> showIngredientFormDialog(
  BuildContext context, {
  Ingredient? initial,
}) => showDialog<Ingredient>(
  context: context,
  builder: (_) => IngredientFormDialog(initial: initial),
);

/// Clean, approachable form dialog for an [Ingredient]:
/// Name, Measurement type, and optional direct Price up front; trim yield %,
/// category, and unit conversions tucked inside an expandable Advanced panel.
class IngredientFormDialog extends ConsumerStatefulWidget {
  const IngredientFormDialog({this.initial, super.key});

  final Ingredient? initial;

  @override
  ConsumerState<IngredientFormDialog> createState() =>
      _IngredientFormDialogState();
}

class _IngredientFormDialogState extends ConsumerState<IngredientFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _categoryController;
  late final TextEditingController _yieldController;
  late final TextEditingController _densityController;
  late final TextEditingController _gramsPerPieceController;
  late Dimension _dimension;
  late Unit _priceUnit;
  late bool _advancedExpanded;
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
    final isCompact = MediaQuery.sizeOf(context).width < 560;
    final horizontalPad = isCompact ? 16.0 : 24.0;

    return AlertDialog(
      titlePadding: EdgeInsetsDirectional.fromSTEB(
        horizontalPad,
        20,
        horizontalPad,
        0,
      ),
      contentPadding: EdgeInsetsDirectional.fromSTEB(
        horizontalPad,
        14,
        horizontalPad,
        16,
      ),
      title: Text(
        isEdit ? l10n.ingredientsFormEditTitle : l10n.ingredientsFormNewTitle,
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(top: 8),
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
                decoration: InputDecoration(
                  labelText: l10n.ingredientsNameLabel,
                ),
              ),
              const SizedBox(height: 12),
              AppSelectField<Dimension>(
                label: l10n.ingredientsDimensionLabel,
                value: _dimension,
                options: [
                  for (final dim in Dimension.values)
                    SelectOption(value: dim, label: localizer.dimension(dim)),
                ],
                onChanged: (value) => setState(() {
                  _dimension = value;
                  _priceUnit = _defaultPriceUnit(value);
                }),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(
                    context,
                  ).scale(1).clamp(1.0, 3.0);
                  final priceField = TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l10n.ingredientsDirectPriceLabel(currency),
                    ),
                  );
                  final unitField = AppSelectField<Unit>(
                    label: l10n.ingredientsPriceUnitLabel,
                    value: _priceUnit,
                    options: [
                      for (final unit in _dimension.units)
                        SelectOption(value: unit, label: localizer.unit(unit)),
                    ],
                    onChanged: (value) => setState(() => _priceUnit = value),
                  );
                  if (constraints.maxWidth / textScale < 280) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        priceField,
                        const SizedBox(height: 12),
                        unitField,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 3, child: priceField),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: unitField),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              Material(
                color: p.surfaceSubtle,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: p.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: _advancedExpanded,
                    onExpansionChanged: (v) =>
                        setState(() => _advancedExpanded = v),
                    tilePadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 14,
                    ),
                    childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                      14,
                      0,
                      14,
                      14,
                    ),
                    title: Text(
                      l10n.ingredientsAdvancedToggle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
                      TextField(
                        controller: _yieldController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.ingredientsYieldLabel,
                          helperText: l10n.ingredientsYieldHelper,
                          helperMaxLines: 3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _densityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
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
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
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
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final parsedYield = parser.tryParse(_yieldController.text);
    if (parsedYield == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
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
      defaultUnitCost = Money(
        parsedPrice,
        workspace.currency,
      ).dividedBy(_priceUnit.factorToBase);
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
      yieldRate: Percentage.fromPercent(parsedYield),
      defaultUnitCost: defaultUnitCost,
      currency: workspace.currency,
      densityGPerMl: densityGPerMl,
      gramsPerPiece: gramsPerPiece,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Ingredient>(:final value):
        Navigator.of(context).pop(value);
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
