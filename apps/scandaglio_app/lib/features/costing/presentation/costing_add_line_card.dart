import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_editor_row.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/inline_editor_card.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Inline card appearing at the top of the Cost & scaling Ingredients list to
/// add one existing or newly typed ingredient directly to [recipe].
class CostingAddLineCard extends ConsumerStatefulWidget {
  const CostingAddLineCard({
    required this.recipe,
    required this.onSaved,
    required this.onCancel,
    super.key,
  });

  final Recipe recipe;
  final ValueChanged<Recipe> onSaved;
  final VoidCallback onCancel;

  @override
  ConsumerState<CostingAddLineCard> createState() => _CostingAddLineCardState();
}

class _CostingAddLineCardState extends ConsumerState<CostingAddLineCard> {
  final RecipeLineDraft _draft = RecipeLineDraft();
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final ingredients =
        ref.watch(ingredientsProvider).asData?.value ?? const [];
    final apUnitCosts = ref.watch(apUnitCostsProvider);
    final currency =
        ref.watch(workspaceProvider).asData?.value.currency ?? 'EUR';

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: InlineEditorCard(
        title: l10n.recipesAddLine,
        saving: _saving,
        subtle: true,
        onCancel: widget.onCancel,
        onSave: _submit,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValidationBanner(messages: _errors),
            if (_errors.isNotEmpty) const SizedBox(height: 10),
            Text(
              l10n.recipesAutoCreateHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            RecipeLineEditorRow(
              draft: _draft,
              ingredients: ingredients,
              apUnitCosts: apUnitCosts,
              currency: currency,
              canRemove: false,
              onChanged: () => setState(() {}),
              onRemove: () {},
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final qty = parser.tryParse(_draft.quantityController.text);
    if (qty == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }
    final workspace = await ref.read(workspaceProvider.future);
    Money? unitPrice;
    Decimal? priceAmount;
    if (_draft.unitPriceController.text.trim().isNotEmpty) {
      final parsedPrice = parser.tryParse(_draft.unitPriceController.text);
      if (parsedPrice == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      unitPrice = Money(parsedPrice, workspace.currency);
      final rawAmount = _draft.priceAmountController.text.trim();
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
    final recipe = widget.recipe;
    final inputs = <QuickRecipeLineInput>[
      // Insert new line at the top so the added ingredient appears first.
      QuickRecipeLineInput(
        ingredientId: _draft.ingredientId,
        ingredientName: _draft.nameController.text,
        quantity: Quantity(qty, _draft.unit),
        unitPrice: unitPrice,
        priceAmount: priceAmount,
        priceUnit: _draft.priceUnit,
      ),
      for (final existingLine in recipe.lines)
        QuickRecipeLineInput(
          id: existingLine.id,
          ingredientId: existingLine.ingredientId,
          ingredientName:
              ingredientsById[existingLine.ingredientId]?.name ?? '',
          quantity: existingLine.quantity,
        ),
    ];

    final result = await ref.read(saveRecipeWithIngredientsProvider)(
      id: recipe.id,
      workspaceId: recipe.workspaceId,
      currency: workspace.currency,
      name: recipe.name,
      portions: recipe.portions,
      qFactor: recipe.qFactor,
      targetFoodCost: recipe.targetFoodCost,
      menuPrice: recipe.menuPrice,
      notes: recipe.notes,
      lines: inputs,
      existingIngredientsById: ingredientsById,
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
}
