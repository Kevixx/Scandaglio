import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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

/// Form dialog for creating or editing an [Ingredient] (US-101, US-102,
/// US-104).
class IngredientFormDialog extends ConsumerStatefulWidget {
  const IngredientFormDialog({this.initial, super.key});

  final Ingredient? initial;

  @override
  ConsumerState<IngredientFormDialog> createState() =>
      _IngredientFormDialogState();
}

class _IngredientFormDialogState extends ConsumerState<IngredientFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _yieldController;
  late final TextEditingController _densityController;
  late final TextEditingController _gramsPerPieceController;
  late Dimension _dimension;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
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
    _dimension = initial?.dimension ?? Dimension.mass;
  }

  @override
  void dispose() {
    _nameController.dispose();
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
    final isEdit = widget.initial != null;

    return AlertDialog(
      title: Text(
        isEdit ? l10n.ingredientsFormEditTitle : l10n.ingredientsFormNewTitle,
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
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
              TextField(
                controller: _categoryController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.ingredientsCategoryLabel,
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
                onChanged: (value) => setState(() => _dimension = value),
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
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.ingredientsConversionsHeading,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _densityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.ingredientsDensityLabel,
                  helperText: l10n.ingredientsDensityHelper,
                  helperMaxLines: 2,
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
                  helperMaxLines: 2,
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

    final workspaceId = await ref.read(activeWorkspaceIdProvider.future);
    final result = await ref.read(saveIngredientProvider)(
      id: widget.initial?.id,
      workspaceId: workspaceId,
      name: _nameController.text,
      category: _categoryController.text,
      dimension: _dimension,
      yieldRate: Percentage.fromPercent(parsedYield),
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
}
