import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/price_analyzer_card.dart';
import 'package:scandaglio_app/features/costing/presentation/price_suggester_card.dart';
import 'package:scandaglio_app/features/costing/presentation/recipe_target_food_cost_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Pricing & profit tab: per-recipe target food cost %, price suggester, and
/// menu price analyzer (US-403, US-404, US-405, US-409).
class PricingTab extends ConsumerStatefulWidget {
  const PricingTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  ConsumerState<PricingTab> createState() => _PricingTabState();
}

class _PricingTabState extends ConsumerState<PricingTab> {
  late final TextEditingController _menuPriceController;

  @override
  void initState() {
    super.initState();
    _menuPriceController = TextEditingController(
      text: widget.snapshot.recipe.menuPrice?.amount.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant PricingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id) {
      _menuPriceController.text =
          widget.snapshot.recipe.menuPrice?.amount.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _menuPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetCard = RecipeTargetFoodCostCard(
      snapshot: widget.snapshot,
      onSaveTarget: _saveTargetFoodCost,
    );
    final suggesterCard = PriceSuggesterCard(
      snapshot: widget.snapshot,
      onApplyMenuPrice: _applyMenuPrice,
    );
    final analyzerCard = PriceAnalyzerCard(
      snapshot: widget.snapshot,
      menuPriceController: _menuPriceController,
      onChanged: () => setState(() {}),
      onSaveMenuPrice: _applyMenuPrice,
    );

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1020),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            targetCard,
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 780) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: suggesterCard),
                      const SizedBox(width: 16),
                      Expanded(child: analyzerCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    suggesterCard,
                    const SizedBox(height: 16),
                    analyzerCard,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyMenuPrice(Money price) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final result = await _saveRecipeUpdate(
      menuPrice: price,
      targetFoodCost: widget.snapshot.recipe.targetFoodCost,
    );
    if (!mounted) return;
    if (result.isOk) {
      setState(() => _menuPriceController.text = price.amount.toString());
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.pricingMenuPriceSaved)));
    }
  }

  Future<List<String>> _saveTargetFoodCost(Percentage? target) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final result = await _saveRecipeUpdate(
      menuPrice: widget.snapshot.recipe.menuPrice,
      targetFoodCost: target,
    );
    if (!mounted) return const [];
    switch (result) {
      case Ok<Recipe>():
        final message = target == null
            ? l10n.pricingRecipeTargetResetDone
            : l10n.pricingRecipeTargetSaved;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(message)));
        return const [];
      case Err<Recipe>(:final failure):
        return DomainLocalizer(l10n).failureMessages(failure);
    }
  }

  Future<Result<Recipe>> _saveRecipeUpdate({
    required Money? menuPrice,
    required Percentage? targetFoodCost,
  }) async {
    final recipe = widget.snapshot.recipe;
    final ws = widget.snapshot.workspace;
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    return ref.read(saveRecipeProvider)(
      id: recipe.id,
      workspaceId: ws.id,
      currency: ws.currency,
      name: recipe.name,
      portions: recipe.portions,
      qFactor: recipe.qFactor,
      targetFoodCost: targetFoodCost,
      menuPrice: menuPrice,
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
  }
}
