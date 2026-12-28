import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_calculator_card.dart';
import 'package:scandaglio_app/features/costing/presentation/recipe_target_food_cost_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Pricing & profit tab: unified two-way Menu price <-> Food cost % calculator
/// paired with the per-recipe target food cost % goal (US-403..405, US-409).
class PricingTab extends ConsumerWidget {
  const PricingTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: AlignmentDirectional.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 920),
      child: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          PricingCalculatorCard(
            snapshot: snapshot,
            onSaveMenuPrice: (price) => _saveMenuPrice(context, ref, price),
          ),
          const SizedBox(height: 16),
          RecipeTargetFoodCostCard(
            snapshot: snapshot,
            onSaveTarget: (target) => _saveTargetFoodCost(context, ref, target),
          ),
        ],
      ),
    ),
  );

  Future<void> _saveMenuPrice(
    BuildContext context,
    WidgetRef ref,
    Money price,
  ) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final result = await _saveRecipeUpdate(
      ref,
      menuPrice: price,
      targetFoodCost: snapshot.recipe.targetFoodCost,
    );
    if (!context.mounted) return;
    if (result.isOk) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.pricingMenuPriceSaved)));
    }
  }

  Future<List<String>> _saveTargetFoodCost(
    BuildContext context,
    WidgetRef ref,
    Percentage? target,
  ) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final result = await _saveRecipeUpdate(
      ref,
      menuPrice: snapshot.recipe.menuPrice,
      targetFoodCost: target,
    );
    if (!context.mounted) return const [];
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

  Future<Result<Recipe>> _saveRecipeUpdate(
    WidgetRef ref, {
    required Money? menuPrice,
    required Percentage? targetFoodCost,
  }) async {
    final recipe = snapshot.recipe;
    final ws = snapshot.workspace;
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
