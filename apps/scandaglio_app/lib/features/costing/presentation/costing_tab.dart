import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_add_line_card.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_line_inline_editor.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_line_tile.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_recipe_inline_editors.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/help_info_icon.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_formulas.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Cost breakdown, interactive portion scaler, and in-place recipe editors
/// (add/edit/remove ingredients, Q-factor override, base portions, and notes)
/// (US-302, US-303, US-401, US-402).
class CostingTab extends ConsumerStatefulWidget {
  const CostingTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  ConsumerState<CostingTab> createState() => _CostingTabState();
}

class _CostingTabState extends ConsumerState<CostingTab> {
  late final TextEditingController _portionsController;
  late Decimal _targetPortions;
  String? _editingLineId;
  bool _addingLine = false;
  bool _editingQFactor = false;
  bool _editingBasePortions = false;

  @override
  void initState() {
    super.initState();
    _targetPortions = widget.snapshot.recipe.portions;
    _portionsController = TextEditingController(
      text: _targetPortions.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant CostingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id) {
      _targetPortions = widget.snapshot.recipe.portions;
      _portionsController.text = _targetPortions.toString();
      _editingLineId = null;
      _addingLine = false;
      _editingQFactor = false;
      _editingBasePortions = false;
    } else if (oldWidget.snapshot.recipe.portions !=
            widget.snapshot.recipe.portions &&
        _targetPortions == oldWidget.snapshot.recipe.portions) {
      _targetPortions = widget.snapshot.recipe.portions;
      _portionsController.text = _targetPortions.toString();
    }
  }

  @override
  void dispose() {
    _portionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final localizer = DomainLocalizer(l10n);
    final ingredientsById =
        ref.watch(allIngredientsMapProvider).asData?.value ?? const {};

    final recipe = widget.snapshot.recipe;
    final cost = widget.snapshot.cost;
    final scaledQuantities = ref
        .watch(recipeScalerProvider)
        .scale(recipe, _targetPortions);
    final scaleFactor = _targetPortions.dividedBy(recipe.portions);
    final scaledSubtotal = cost.subtotal * scaleFactor;
    final scaledQFactor = cost.qFactorAmount * scaleFactor;
    final scaledTotal = cost.total * scaleFactor;
    final maxLineCost = _highestLineCost(cost.lines);

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            if (!cost.isComplete) ...[
              _UnpricedWarningBanner(message: l10n.recipesUnpricedWarning),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                KpiTile(
                  label: l10n.recipesCardCostPerPlate,
                  value: moneyFmt.format(cost.perPortion),
                  accentColor: Theme.of(context).colorScheme.primary,
                ),
                KpiTile(
                  label: l10n.costingBatchTotalLabel(
                    localizer.portions(_targetPortions, locale),
                  ),
                  value: moneyFmt.format(scaledTotal),
                ),
                KpiTile(
                  label: l10n.costingQFactorTileLabel(
                    pctFmt.formatCompact(cost.qFactor),
                  ),
                  value: moneyFmt.format(scaledQFactor),
                  accentColor: recipe.qFactor != null ? p.accent : null,
                  onTap: () =>
                      setState(() => _editingQFactor = !_editingQFactor),
                  tapTooltip: l10n.costingEditQFactorTooltip,
                  labelTrailing: HelpInfoIcon(
                    title: l10n.helpQFactorTitle,
                    body: l10n.helpQFactorBody,
                    semanticLabel: l10n.helpQFactorTooltip,
                    compact: true,
                  ),
                ),
              ],
            ),
            if (_editingQFactor) ...[
              const SizedBox(height: 12),
              RecipeQFactorInlineEditor(
                recipeQFactor: recipe.qFactor,
                workspaceDefault: widget.snapshot.workspace.defaultQFactor,
                onSave: (nextQ) =>
                    _saveRecipePatch(qFactor: nextQ, updateQFactor: true),
                onClose: () => setState(() => _editingQFactor = false),
              ),
            ],
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.costingScaleHeading,
              trailing: _buildBasePortionsPill(l10n, localizer, locale, p),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_editingBasePortions) ...[
                    RecipeBasePortionsInlineEditor(
                      initialPortions: recipe.portions,
                      onSave: (next) => _saveRecipePatch(portions: next),
                      onClose: () =>
                          setState(() => _editingBasePortions = false),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 230),
                      child: TextField(
                        controller: _portionsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.costingScalePortionsLabel,
                          suffixIcon: HelpInfoIcon(
                            title: l10n.helpPortionScalingTitle,
                            body: l10n.helpPortionScalingBody,
                            semanticLabel: l10n.helpPortionScalingTooltip,
                          ),
                        ),
                        onChanged: (raw) {
                          final parsed = const DecimalInputParser().tryParse(
                            raw,
                          );
                          if (parsed != null && parsed.isPositive) {
                            setState(() => _targetPortions = parsed);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.recipesLinesHeading,
              trailing: OutlinedButton.icon(
                onPressed: () => setState(() {
                  _addingLine = true;
                  _editingLineId = null;
                }),
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.recipesAddLine),
              ),
              child: Column(
                children: [
                  if (_addingLine)
                    CostingAddLineCard(
                      key: const ValueKey('costing-add-line'),
                      recipe: recipe,
                      onSaved: (_) => setState(() => _addingLine = false),
                      onCancel: () => setState(() => _addingLine = false),
                    ),
                  for (final line in cost.lines)
                    Builder(
                      builder: (context) {
                        final ing = ingredientsById[line.ingredientId];
                        if (_editingLineId == line.recipeLineId &&
                            ing != null) {
                          return CostingLineInlineEditor(
                            key: ValueKey('edit-line-${line.recipeLineId}'),
                            recipe: recipe,
                            line: line,
                            ingredient: ing,
                            onSaved: (_) =>
                                setState(() => _editingLineId = null),
                            onCancel: () =>
                                setState(() => _editingLineId = null),
                            onRemove: recipe.lines.length > 1
                                ? () => _removeLine(line.recipeLineId)
                                : null,
                          );
                        }
                        return CostingLineTile(
                          line: line,
                          ingredient: ing,
                          scaledQuantity:
                              scaledQuantities[line.recipeLineId] ??
                              line.quantity,
                          scaleFactor: scaleFactor,
                          isTopDriver:
                              maxLineCost != null &&
                              line.cost != null &&
                              line.cost == maxLineCost &&
                              cost.lines.length > 1,
                          onEdit: ing == null
                              ? null
                              : () => setState(() {
                                  _addingLine = false;
                                  _editingLineId = line.recipeLineId;
                                }),
                        );
                      },
                    ),
                  const Divider(height: 24),
                  _SummaryRow(
                    label: l10n.costingSubtotalLabel,
                    value: moneyFmt.format(scaledSubtotal),
                  ),
                  const SizedBox(height: 6),
                  _SummaryRow(
                    label: l10n.costingQFactorRowLabel(
                      pctFmt.formatCompact(cost.qFactor),
                    ),
                    value: moneyFmt.format(scaledQFactor),
                    labelTrailing: HelpInfoIcon(
                      title: l10n.helpQFactorTitle,
                      body: l10n.helpQFactorBody,
                      semanticLabel: l10n.helpQFactorTooltip,
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: l10n.costingBatchTotalLabel(
                      localizer.portions(_targetPortions, locale),
                    ),
                    value: moneyFmt.format(scaledTotal),
                    bold: true,
                  ),
                  const SizedBox(height: 12),
                  MathFormulaBlock(
                    equations: ScandaglioFormulas.plateCostLive(
                      subtotal: moneyFmt.format(scaledSubtotal),
                      qFactorPercent: pctFmt.formatCompact(cost.qFactor),
                      portions: localizer.portions(_targetPortions, locale),
                      perPortion: moneyFmt.format(cost.perPortion),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RecipeNotesCard(
              notes: recipe.notes,
              onSave: (notes) => _saveRecipePatch(notes: notes),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasePortionsPill(
    AppLocalizations l10n,
    DomainLocalizer localizer,
    String locale,
    AppPalette p,
  ) {
    final label = l10n.costingBaseYieldLabel(
      localizer.portions(widget.snapshot.recipe.portions, locale),
    );
    final bg = _editingBasePortions ? p.accentSoft : p.surfaceSubtle;
    final fg = _editingBasePortions ? p.accent : p.inkMuted;
    final border = _editingBasePortions
        ? p.accent.withValues(alpha: 0.4)
        : p.border;

    return Tooltip(
      message: l10n.costingEditBasePortionsTooltip,
      child: Semantics(
        button: true,
        label: l10n.costingEditBasePortionsTooltip,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: BorderSide(color: border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                setState(() => _editingBasePortions = !_editingBasePortions),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _editingBasePortions ? Icons.close : Icons.edit_outlined,
                    size: 14,
                    color: fg,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<List<String>> _saveRecipePatch({
    Decimal? portions,
    Percentage? qFactor,
    bool updateQFactor = false,
    String? notes,
    List<RecipeLineInput>? linesOverride,
  }) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final recipe = widget.snapshot.recipe;
    final ws = widget.snapshot.workspace;
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final result = await ref.read(saveRecipeProvider)(
      id: recipe.id,
      workspaceId: ws.id,
      currency: ws.currency,
      name: recipe.name,
      portions: portions ?? recipe.portions,
      qFactor: updateQFactor ? qFactor : recipe.qFactor,
      targetFoodCost: recipe.targetFoodCost,
      menuPrice: recipe.menuPrice,
      notes: notes ?? recipe.notes,
      ingredientsById: ingredientsById,
      lines:
          linesOverride ??
          [
            for (final line in recipe.lines)
              RecipeLineInput(
                id: line.id,
                ingredientId: line.ingredientId,
                quantity: line.quantity,
              ),
          ],
    );
    if (!mounted) return const [];
    return switch (result) {
      Ok<Recipe>() => const [],
      Err<Recipe>(:final failure) => DomainLocalizer(
        l10n,
      ).failureMessages(failure),
    };
  }

  Future<void> _removeLine(String recipeLineId) async {
    final remaining = [
      for (final line in widget.snapshot.recipe.lines)
        if (line.id != recipeLineId)
          RecipeLineInput(
            id: line.id,
            ingredientId: line.ingredientId,
            quantity: line.quantity,
          ),
    ];
    final errors = await _saveRecipePatch(linesOverride: remaining);
    if (mounted && errors.isEmpty) {
      setState(() => _editingLineId = null);
    }
  }

  Money? _highestLineCost(List<LineCost> lines) {
    Money? best;
    for (final line in lines) {
      final cost = line.cost;
      if (cost != null && (best == null || cost.compareTo(best) > 0)) {
        best = cost;
      }
    }
    return best;
  }
}

class _UnpricedWarningBanner extends StatelessWidget {
  const _UnpricedWarningBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: colors.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.labelTrailing,
  });

  final String label;
  final String value;
  final bool bold;
  final Widget? labelTrailing;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    final leading = labelTrailing == null
        ? Text(label, style: style)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(label, style: style)),
              const SizedBox(width: 4),
              labelTrailing!,
            ],
          );
    return ResponsiveHeader(
      stackBelow: 240,
      verticalGap: 2,
      leading: leading,
      trailing: Text(
        value,
        style: style?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
