import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_form_dialog.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_editor_row.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Opens a dialog to create or edit a [Recipe] (1 or N portions).
Future<Recipe?> showRecipeFormDialog(
  BuildContext context, {
  Recipe? initial,
}) => showDialog<Recipe>(
  context: context,
  builder: (_) => RecipeFormDialog(initial: initial),
);

/// Recipe editor supporting 1-portion default or multi-portion batches,
/// optional Q-factor override, menu price, and inline ingredient creation.
class RecipeFormDialog extends ConsumerStatefulWidget {
  const RecipeFormDialog({this.initial, super.key});

  final Recipe? initial;

  @override
  ConsumerState<RecipeFormDialog> createState() => _RecipeFormDialogState();
}

class _RecipeFormDialogState extends ConsumerState<RecipeFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _portionsController;
  late final TextEditingController _qFactorController;
  late final TextEditingController _targetFoodCostController;
  late final TextEditingController _menuPriceController;
  late final TextEditingController _notesController;
  final List<RecipeLineDraft> _drafts = [];
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _portionsController = TextEditingController(
      text: initial?.portions.toString() ?? '1',
    );
    _qFactorController = TextEditingController(
      text: initial?.qFactor == null
          ? ''
          : const PercentageFormatter('en').formatEditable(
              initial!.qFactor!, // Checked non-null in condition.
            ),
    );
    _targetFoodCostController = TextEditingController(
      text: initial?.targetFoodCost == null
          ? ''
          : const PercentageFormatter('en').formatEditable(
              initial!.targetFoodCost!, // Checked non-null in condition.
            ),
    );
    _menuPriceController = TextEditingController(
      text: initial?.menuPrice?.amount.toString() ?? '',
    );
    _notesController = TextEditingController(text: initial?.notes ?? '');
    if (initial != null && initial.lines.isNotEmpty) {
      for (final line in initial.lines) {
        _drafts.add(
          RecipeLineDraft(
            id: line.id,
            ingredientId: line.ingredientId,
            quantity: line.quantity.amount.toString(),
            unit: line.quantity.unit,
          ),
        );
      }
    } else {
      _drafts.add(RecipeLineDraft());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _portionsController.dispose();
    _qFactorController.dispose();
    _targetFoodCostController.dispose();
    _menuPriceController.dispose();
    _notesController.dispose();
    for (final draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ingredients =
        ref.watch(ingredientsProvider).asData?.value ?? const [];
    final workspace = ref.watch(workspaceProvider).asData?.value;
    final currency = workspace?.currency ?? 'EUR';
    final defaultQ = workspace == null
        ? '3%'
        : PercentageFormatter(locale).formatCompact(workspace.defaultQFactor);
    final defaultTargetFc = workspace == null
        ? '30%'
        : PercentageFormatter(locale).formatCompact(workspace.targetFoodCost);

    return AlertDialog(
      title: Text(
        widget.initial == null
            ? l10n.recipesFormNewTitle
            : l10n.recipesFormEditTitle,
      ),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValidationBanner(messages: _errors),
              if (_errors.isNotEmpty) const SizedBox(height: 12),
              _buildMetaFields(l10n, currency, defaultQ, defaultTargetFc),
              const SizedBox(height: 16),
              _buildLinesHeader(l10n),
              const SizedBox(height: 8),
              for (var i = 0; i < _drafts.length; i++)
                RecipeLineEditorRow(
                  draft: _drafts[i],
                  ingredients: ingredients,
                  canRemove: _drafts.length > 1,
                  onChanged: () => setState(() {}),
                  onRemove: () => setState(() => _drafts.removeAt(i).dispose()),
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

  Widget _buildMetaFields(
    AppLocalizations l10n,
    String currency,
    String defaultQ,
    String defaultTargetFc,
  ) => Column(
    children: [
      TextField(
        controller: _nameController,
        autofocus: true,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: l10n.recipesNameLabel),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          SizedBox(
            width: 150,
            child: TextField(
              controller: _portionsController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.recipesPortionsLabel),
            ),
          ),
          SizedBox(
            width: 240,
            child: TextField(
              controller: _qFactorController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.recipesQFactorLabel(defaultQ),
              ),
            ),
          ),
          SizedBox(
            width: 260,
            child: TextField(
              controller: _targetFoodCostController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.recipesTargetFoodCostLabel(defaultTargetFc),
              ),
            ),
          ),
          SizedBox(
            width: 220,
            child: TextField(
              controller: _menuPriceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.recipesMenuPriceLabel(currency),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _notesController,
        decoration: InputDecoration(labelText: l10n.recipesNotesLabel),
      ),
    ],
  );

  Widget _buildLinesHeader(AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: Text(
          l10n.recipesLinesHeading,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      TextButton.icon(
        onPressed: _createIngredientInline,
        icon: const Icon(Icons.add_circle_outline, size: 18),
        label: Text(l10n.purchasesNewIngredientInline),
      ),
      const SizedBox(width: 4),
      OutlinedButton.icon(
        onPressed: () => setState(() => _drafts.add(RecipeLineDraft())),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.recipesAddLine),
      ),
    ],
  );

  Future<void> _createIngredientInline() async {
    final created = await showIngredientFormDialog(context);
    if (created == null || !mounted) return;
    setState(() {
      final target = _drafts.where((d) => d.ingredientId == null).firstOrNull;
      if (target != null) {
        target
          ..ingredientId = created.id
          ..unit = created.dimension.baseUnit;
      } else {
        _drafts.add(
          RecipeLineDraft(
            ingredientId: created.id,
            unit: created.dimension.baseUnit,
          ),
        );
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final portions = parser.tryParse(_portionsController.text);
    if (portions == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }

    Percentage? qFactor;
    if (_qFactorController.text.trim().isNotEmpty) {
      final parsedQ = parser.tryParse(_qFactorController.text);
      if (parsedQ == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      qFactor = Percentage.fromPercent(parsedQ);
    }

    Percentage? targetFoodCost;
    if (_targetFoodCostController.text.trim().isNotEmpty) {
      final parsedTarget = parser.tryParse(_targetFoodCostController.text);
      if (parsedTarget == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      targetFoodCost = Percentage.fromPercent(parsedTarget);
    }

    final workspace = await ref.read(workspaceProvider.future);
    Money? menuPrice;
    if (_menuPriceController.text.trim().isNotEmpty) {
      final parsedPrice = parser.tryParse(_menuPriceController.text);
      if (parsedPrice == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      menuPrice = Money(parsedPrice, workspace.currency);
    }

    final inputs = <RecipeLineInput>[];
    for (final draft in _drafts) {
      final qty = parser.tryParse(draft.quantityController.text);
      if (qty == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      inputs.add(
        RecipeLineInput(
          id: draft.id,
          ingredientId: draft.ingredientId ?? '',
          quantity: Quantity(qty, draft.unit),
        ),
      );
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final result = await ref.read(saveRecipeProvider)(
      id: widget.initial?.id,
      workspaceId: workspace.id,
      currency: workspace.currency,
      name: _nameController.text,
      portions: portions,
      qFactor: qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
      notes: _notesController.text,
      lines: inputs,
      ingredientsById: ingredientsById,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Recipe>(:final value):
        Navigator.of(context).pop(value);
      case Err<Recipe>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }
}
