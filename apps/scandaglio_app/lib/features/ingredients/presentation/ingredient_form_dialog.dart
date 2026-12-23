import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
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

/// Form dialog for creating or editing an [Ingredient] (US-101, US-102).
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
    _dimension = initial?.dimension ?? Dimension.mass;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _yieldController.dispose();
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
        constraints: const BoxConstraints(maxWidth: 440),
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
              DropdownButtonFormField<Dimension>(
                initialValue: _dimension,
                decoration: InputDecoration(
                  labelText: l10n.ingredientsDimensionLabel,
                ),
                items: [
                  for (final dim in Dimension.values)
                    DropdownMenuItem(
                      value: dim,
                      child: Text(localizer.dimension(dim)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _dimension = value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _yieldController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.ingredientsYieldLabel,
                  helperText: l10n.ingredientsYieldHelper,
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
    final parsedYield = const DecimalInputParser().tryParse(
      _yieldController.text,
    );
    if (parsedYield == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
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
