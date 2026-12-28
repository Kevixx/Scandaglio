import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_tab.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_tab.dart';
import 'package:scandaglio_app/features/production/presentation/production_tab.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_editor_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/kpi_tile.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Tabbed detail view for a single recipe with an always-visible hero metric
/// summary strip above Cost & scaling, Pricing & profit, and Stock & leftovers,
/// plus in-place recipe editing mode.
class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  bool _editing = false;

  @override
  void didUpdateWidget(covariant RecipeDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recipeId != widget.recipeId) {
      _editing = false;
    }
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
    final tabBar = TabBar(
      tabs: [
        Tab(
          icon: const Icon(Icons.calculate_outlined, size: 18),
          text: l10n.recipesTabCosting,
        ),
        Tab(
          icon: const Icon(Icons.sell_outlined, size: 18),
          text: l10n.recipesTabPricing,
        ),
        Tab(
          icon: const Icon(Icons.inventory_2_outlined, size: 18),
          text: l10n.recipesTabProduction,
        ),
      ],
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: isCompact
              ? MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Text(
                    snapshot.recipe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : Text(snapshot.recipe.name),
          actions: [
            IconButton(
              tooltip: _editing ? l10n.commonCancel : l10n.commonEdit,
              onPressed: () => setState(() => _editing = !_editing),
              icon: Semantics(
                label: _editing ? l10n.commonCancel : l10n.commonEdit,
                child: Icon(
                  _editing ? Icons.close_rounded : Icons.edit_outlined,
                ),
              ),
            ),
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
        body: _editing
            ? Align(
                alignment: AlignmentDirectional.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: ListView(
                    padding: const EdgeInsetsDirectional.all(16),
                    children: [
                      RecipeEditorCard(
                        key: ValueKey('edit-recipe-${snapshot.recipe.id}'),
                        initial: snapshot.recipe,
                        onSaved: (_) => setState(() => _editing = false),
                        onCancel: () => setState(() => _editing = false),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  _RecipeHeroBar(snapshot: snapshot),
                  Container(
                    decoration: BoxDecoration(
                      color: p.surface,
                      border: Border(
                        top: BorderSide(color: p.border),
                        bottom: BorderSide(color: p.border),
                      ),
                    ),
                    child: isCompact
                        ? MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.15,
                            child: tabBar,
                          )
                        : tabBar,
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
        analysis.foodCost > snapshot.effectiveTargetFoodCost;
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
