import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_tab.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_tab.dart';
import 'package:scandaglio_app/features/production/presentation/production_tab.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Tabbed detail view for a single recipe with inline editing directly inside
/// the title bar and the three sub-tabs (Cost & scaling, Pricing & profit,
/// Stock & leftovers).
class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  final TextEditingController _nameController = TextEditingController();
  bool _renaming = false;
  bool _savingName = false;

  @override
  void didUpdateWidget(covariant RecipeDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipeId != widget.recipeId) {
      _renaming = false;
      _savingName = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final snapshot = ref.watch(recipeSnapshotProvider(widget.recipeId));
    final p = AppPalette.of(context);

    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.recipesDetailNotFound)),
      );
    }

    final isCompact = MediaQuery.sizeOf(context).width < 560;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: _renaming
              ? TextField(
                  controller: _nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _saveRename(snapshot),
                  decoration: InputDecoration(
                    hintText: l10n.recipesNameLabel,
                    isDense: true,
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                )
              : _buildTappableTitle(snapshot, l10n, p, isCompact: isCompact),
          actions: _renaming
              ? [
                  IconButton(
                    tooltip: l10n.commonSave,
                    onPressed: _savingName ? null : () => _saveRename(snapshot),
                    icon: Semantics(
                      label: l10n.commonSave,
                      child: const Icon(Icons.check_rounded),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonCancel,
                    onPressed: _savingName
                        ? null
                        : () => setState(() => _renaming = false),
                    icon: Semantics(
                      label: l10n.commonCancel,
                      child: const Icon(Icons.close_rounded),
                    ),
                  ),
                  const SizedBox(width: 6),
                ]
              : [
                  IconButton(
                    tooltip: l10n.commonDelete,
                    onPressed: () => _delete(context, snapshot.recipe),
                    icon: Semantics(
                      label: l10n.commonDelete,
                      child: const Icon(Icons.delete_outline),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
        ),
        body: Column(
          children: [
            _RecipeHeroBar(snapshot: snapshot),
            _AdaptiveRecipeTabBar(
              costingLabel: l10n.recipesTabCosting,
              pricingLabel: l10n.recipesTabPricing,
              productionLabel: l10n.recipesTabProduction,
              isCompact: isCompact,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  CostingTab(snapshot: snapshot),
                  PricingTab(snapshot: snapshot),
                  ProductionTab(snapshot: snapshot),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTappableTitle(
    RecipeSnapshot snapshot,
    AppLocalizations l10n,
    AppPalette p, {
    required bool isCompact,
  }) {
    final titleRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            snapshot.recipe.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        Icon(Icons.edit_outlined, size: 16, color: p.inkMuted),
      ],
    );
    final tappable = Tooltip(
      message: l10n.recipesRenameTooltip,
      child: Semantics(
        button: true,
        label: l10n.recipesRenameTooltip,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() {
            _nameController.text = snapshot.recipe.name;
            _renaming = true;
          }),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 4,
              vertical: 4,
            ),
            child: titleRow,
          ),
        ),
      ),
    );
    if (!isCompact) return tappable;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: tappable,
    );
  }

  Future<void> _saveRename(RecipeSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final recipe = snapshot.recipe;
    final ws = snapshot.workspace;
    setState(() => _savingName = true);
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final result = await ref.read(saveRecipeProvider)(
      id: recipe.id,
      workspaceId: ws.id,
      currency: ws.currency,
      name: _nameController.text,
      portions: recipe.portions,
      qFactor: recipe.qFactor,
      targetFoodCost: recipe.targetFoodCost,
      menuPrice: recipe.menuPrice,
      notes: recipe.notes,
      ingredientsById: ingredientsById,
      lines: [
        for (final line in recipe.lines)
          RecipeLineInput(
            id: line.id,
            ingredientId: line.ingredientId,
            quantity: line.quantity,
          ),
      ],
    );
    if (!mounted) return;
    switch (result) {
      case Ok<Recipe>():
        setState(() {
          _savingName = false;
          _renaming = false;
        });
      case Err<Recipe>(:final failure):
        setState(() => _savingName = false);
        final msg = DomainLocalizer(l10n).failureMessages(failure).join(' ');
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _delete(BuildContext context, Recipe recipe) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      itemName: recipe.name,
    );
    if (!confirmed) return;
    await ref.read(deleteRecipeProvider)(recipe.id);
    if (context.mounted) context.go('/recipes');
  }
}

class _AdaptiveRecipeTabBar extends StatelessWidget {
  const _AdaptiveRecipeTabBar({
    required this.costingLabel,
    required this.pricingLabel,
    required this.productionLabel,
    required this.isCompact,
  });

  final String costingLabel;
  final String pricingLabel;
  final String productionLabel;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final tabTheme = Theme.of(context).tabBarTheme;
    final baseStyle =
        tabTheme.labelStyle ?? Theme.of(context).textTheme.titleSmall;
    final rawScaler = MediaQuery.textScalerOf(context);
    final effectiveScaler = isCompact
        ? rawScaler.clamp(maxScaleFactor: 1.35)
        : rawScaler;
    final direction = Directionality.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(
          top: BorderSide(color: p.border),
          bottom: BorderSide(color: p.border),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labels = [costingLabel, pricingLabel, productionLabel];
          final labelWidths = [
            for (final label in labels)
              _measureWidth(
                label,
                style: baseStyle,
                textScaler: effectiveScaler,
                textDirection: direction,
              ),
          ];
          final maxLabelWidth = labelWidths.reduce((a, b) => a > b ? a : b);
          final slotWidth = constraints.maxWidth / labels.length;
          final fixedHorizontalPad = isCompact ? 8.0 : 16.0;
          final needsScroll =
              maxLabelWidth + (fixedHorizontalPad * 2) + 4 > slotWidth;
          final totalScrollableWidth = labelWidths.fold<double>(
            0,
            (sum, w) => sum + w + 32,
          );
          final tabAlignment = !needsScroll
              ? TabAlignment.fill
              : (totalScrollableWidth > constraints.maxWidth
                    ? TabAlignment.start
                    : TabAlignment.center);

          final bar = TabBar(
            isScrollable: needsScroll,
            tabAlignment: tabAlignment,
            dividerHeight: 0,
            labelPadding: EdgeInsetsDirectional.symmetric(
              horizontal: needsScroll ? 16 : fixedHorizontalPad,
            ),
            tabs: [
              Tab(
                icon: const Icon(Icons.calculate_outlined, size: 18),
                text: costingLabel,
              ),
              Tab(
                icon: const Icon(Icons.sell_outlined, size: 18),
                text: pricingLabel,
              ),
              Tab(
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                text: productionLabel,
              ),
            ],
          );

          if (!isCompact) return bar;
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: effectiveScaler),
            child: bar,
          );
        },
      ),
    );
  }

  static double _measureWidth(
    String text, {
    required TextStyle? style,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    return painter.width;
  }
}

class _RecipeHeroBar extends StatelessWidget {
  const _RecipeHeroBar({required this.snapshot});

  final RecipeSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final analysis = snapshot.priceAnalysis;
    final overTarget =
        analysis != null &&
        analysis.foodCost > snapshot.workspace.targetFoodCost;
    final isCompact = MediaQuery.sizeOf(context).width < 560;

    final tiles = <Widget>[
      KpiTile(
        label: l10n.recipesCardCostPerPlate,
        value: moneyFmt.format(snapshot.cost.perPortion),
        accentColor: p.accent,
      ),
      if (analysis != null) ...[
        KpiTile(
          label: l10n.recipesCardMenuPrice,
          value: moneyFmt.format(analysis.gross),
        ),
        KpiTile(
          label: l10n.recipesCardProfit,
          value: moneyFmt.format(analysis.grossProfit),
          accentColor: p.positive,
        ),
        KpiTile(
          label: l10n.recipesCardFoodCost,
          value: pctFmt.format(analysis.foodCost),
          accentColor: overTarget ? p.danger : p.positive,
        ),
      ],
      if (snapshot.hasTrackedStock)
        KpiTile(
          label: l10n.recipesCardMaxPortions,
          value: l10n.commonPortionsCount(snapshot.productionPlan.maxPortions),
        ),
    ];

    if (isCompact) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
        child: Row(
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              tiles[i],
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 14),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(spacing: 10, runSpacing: 10, children: tiles),
      ),
    );
  }
}
