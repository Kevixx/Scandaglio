import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_editor_row.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_live_preview_bar.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Opens the direct Recipe / Food Cost Calculator dialog, optionally pre-filled
/// from an existing [initial] recipe or an [aiDraft] proposed by the AI
/// assistant (US-308).
Future<Recipe?> showRecipeFormDialog(
  BuildContext context, {
  Recipe? initial,
  AiRecipeDraft? aiDraft,
}) => showDialog<Recipe>(
  context: context,
  builder: (_) => RecipeFormDialog(initial: initial, aiDraft: aiDraft),
);

/// Direct food-cost calculator editor: enter dish name, portions, optional
/// menu price & target food cost %, and inline ingredients with prices.
/// Any newly typed ingredient is automatically saved to the pantry.
class RecipeFormDialog extends ConsumerStatefulWidget {
  const RecipeFormDialog({this.initial, this.aiDraft, super.key});

  final Recipe? initial;
  final AiRecipeDraft? aiDraft;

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
  late bool _moreOptionsExpanded;
  final List<RecipeLineDraft> _drafts = [];
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final aiDraft = initial == null ? widget.aiDraft : null;
    final ingredientsById =
        ref.read(allIngredientsMapProvider).asData?.value ?? const {};
    final apUnitCosts = ref.read(apUnitCostsProvider);

    _nameController = TextEditingController(
      text: initial?.name ?? aiDraft?.name ?? '',
    );
    _portionsController = TextEditingController(
      text: initial?.portions.toString() ?? aiDraft?.portions.toString() ?? '1',
    );
    final seedQFactor = initial?.qFactor ?? aiDraft?.qFactor;
    _qFactorController = TextEditingController(
      text: seedQFactor == null
          ? ''
          : const PercentageFormatter('en').formatEditable(seedQFactor),
    );
    final seedTargetFc = initial?.targetFoodCost ?? aiDraft?.targetFoodCost;
    _targetFoodCostController = TextEditingController(
      text: seedTargetFc == null
          ? ''
          : const PercentageFormatter('en').formatEditable(seedTargetFc),
    );
    final seedMenuPrice = initial?.menuPrice ?? aiDraft?.suggestedMenuPrice;
    _menuPriceController = TextEditingController(
      text: seedMenuPrice?.amount.toString() ?? '',
    );
    final seedNotes = initial?.notes ?? aiDraft?.notes ?? '';
    _notesController = TextEditingController(text: seedNotes);
    _moreOptionsExpanded = seedQFactor != null || seedNotes.isNotEmpty;

    if (initial != null && initial.lines.isNotEmpty) {
      for (final line in initial.lines) {
        final ing = ingredientsById[line.ingredientId];
        final priceUnit = RecipeLineDraft.defaultPriceUnitFor(
          ing?.dimension ?? line.quantity.dimension,
        );
        final knownCost = apUnitCosts[line.ingredientId];
        _drafts.add(
          RecipeLineDraft(
            id: line.id,
            ingredientId: line.ingredientId,
            ingredientName: ing?.name ?? '',
            quantity: line.quantity.amount.toString(),
            unit: line.quantity.unit,
            priceUnit: priceUnit,
            unitPrice: knownCost == null
                ? ''
                : RecipeLineDraft.formatUnitPrice(knownCost, priceUnit),
          ),
        );
      }
    } else if (aiDraft != null && aiDraft.lines.isNotEmpty) {
      final byLowerName = <String, Ingredient>{
        for (final ing in ingredientsById.values)
          if (!ing.isDeleted) ing.name.trim().toLowerCase(): ing,
      };
      for (final line in aiDraft.lines) {
        final matched = byLowerName[line.ingredientName.trim().toLowerCase()];
        final knownCost = matched == null ? null : apUnitCosts[matched.id];
        final priceUnit =
            line.priceUnit ??
            RecipeLineDraft.defaultPriceUnitFor(line.quantity.dimension);
        final unitPriceText = knownCost != null && matched != null
            ? RecipeLineDraft.formatUnitPrice(
                knownCost,
                priceUnit.dimension == matched.dimension
                    ? priceUnit
                    : RecipeLineDraft.defaultPriceUnitFor(matched.dimension),
              )
            : (line.unitPrice?.amount.toString() ?? '');
        _drafts.add(
          RecipeLineDraft(
            ingredientId: matched?.id,
            ingredientName: matched?.name ?? line.ingredientName,
            quantity: line.quantity.amount.toString(),
            unit: line.quantity.unit,
            priceUnit: knownCost != null && matched != null
                ? (priceUnit.dimension == matched.dimension
                      ? priceUnit
                      : RecipeLineDraft.defaultPriceUnitFor(matched.dimension))
                : priceUnit,
            unitPrice: unitPriceText,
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
    final p = AppPalette.of(context);
    final ingredients =
        ref.watch(ingredientsProvider).asData?.value ?? const [];
    final apUnitCosts = ref.watch(apUnitCostsProvider);
    final workspace = ref.watch(workspaceProvider).asData?.value;
    final currency = workspace?.currency ?? 'EUR';
    final defaultQ = workspace == null
        ? '3%'
        : PercentageFormatter(locale).formatCompact(workspace.defaultQFactor);
    final defaultTargetFc = workspace == null
        ? '30%'
        : PercentageFormatter(locale).formatCompact(workspace.targetFoodCost);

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
        widget.initial == null
            ? l10n.recipesFormNewTitle
            : l10n.recipesFormEditTitle,
      ),
      content: SizedBox(
        width: 780,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValidationBanner(messages: _errors),
              if (_errors.isNotEmpty) const SizedBox(height: 12),
              _buildCoreFields(l10n, currency, defaultTargetFc),
              const SizedBox(height: 16),
              _buildLinesHeader(l10n),
              const SizedBox(height: 4),
              Text(
                l10n.recipesAutoCreateHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < _drafts.length; i++)
                RecipeLineEditorRow(
                  draft: _drafts[i],
                  ingredients: ingredients,
                  apUnitCosts: apUnitCosts,
                  currency: currency,
                  canRemove: _drafts.length > 1,
                  onChanged: () => setState(() {}),
                  onRemove: () => setState(() => _drafts.removeAt(i).dispose()),
                ),
              if (workspace != null) ...[
                const SizedBox(height: 6),
                RecipeLivePreviewBar(
                  drafts: _drafts,
                  ingredients: ingredients,
                  workspace: workspace,
                  portionsText: _portionsController.text,
                  qFactorText: _qFactorController.text,
                  targetFoodCostText: _targetFoodCostController.text,
                  menuPriceText: _menuPriceController.text,
                ),
              ],
              const SizedBox(height: 14),
              _buildMoreOptions(l10n, p, defaultQ),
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

  Widget _buildCoreFields(
    AppLocalizations l10n,
    String currency,
    String defaultTargetFc,
  ) {
    final portionsField = TextField(
      controller: _portionsController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: l10n.recipesPortionsLabel),
    );
    final menuPriceField = TextField(
      controller: _menuPriceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: l10n.recipesMenuPriceLabel(currency),
      ),
    );
    final targetField = TextField(
      controller: _targetFoodCostController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: l10n.recipesTargetFoodCostLabel(defaultTargetFc),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _nameController,
          autofocus: true,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.recipesNameLabel),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(
              context,
            ).scale(1).clamp(1.0, 3.0);
            if (constraints.maxWidth / textScale < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  portionsField,
                  const SizedBox(height: 12),
                  menuPriceField,
                  const SizedBox(height: 12),
                  targetField,
                ],
              );
            }
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(width: 150, child: portionsField),
                SizedBox(width: 240, child: menuPriceField),
                SizedBox(width: 280, child: targetField),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildLinesHeader(AppLocalizations l10n) => ResponsiveHeader(
    stackBelow: 440,
    leading: Text(
      l10n.recipesLinesHeading,
      style: Theme.of(context).textTheme.titleSmall,
    ),
    trailing: OutlinedButton.icon(
      onPressed: () => setState(() => _drafts.add(RecipeLineDraft())),
      icon: const Icon(Icons.add, size: 18),
      label: Text(l10n.recipesAddLine),
    ),
  );

  Widget _buildMoreOptions(
    AppLocalizations l10n,
    AppPalette p,
    String defaultQ,
  ) => Material(
    color: p.surfaceSubtle,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: p.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: _moreOptionsExpanded,
        onExpansionChanged: (v) => setState(() => _moreOptionsExpanded = v),
        tilePadding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 14, 14),
        title: Text(
          l10n.recipesMoreOptionsLabel,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        children: [
          const SizedBox(height: 6),
          TextField(
            controller: _qFactorController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.recipesQFactorLabel(defaultQ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            decoration: InputDecoration(labelText: l10n.recipesNotesLabel),
          ),
        ],
      ),
    ),
  );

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

    final inputs = <QuickRecipeLineInput>[];
    for (final draft in _drafts) {
      final qty = parser.tryParse(draft.quantityController.text);
      if (qty == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      Money? unitPrice;
      if (draft.unitPriceController.text.trim().isNotEmpty) {
        final parsedUnitPrice = parser.tryParse(draft.unitPriceController.text);
        if (parsedUnitPrice == null) {
          setState(() => _errors = [l10n.validationInvalidNumber]);
          return;
        }
        unitPrice = Money(parsedUnitPrice, workspace.currency);
      }
      inputs.add(
        QuickRecipeLineInput(
          id: draft.id,
          ingredientId: draft.ingredientId,
          ingredientName: draft.nameController.text,
          quantity: Quantity(qty, draft.unit),
          unitPrice: unitPrice,
          priceUnit: draft.priceUnit,
        ),
      );
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final result = await ref.read(saveRecipeWithIngredientsProvider)(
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
      existingIngredientsById: ingredientsById,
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
