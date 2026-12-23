import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Combined read model for displaying a recipe with its live cost, pricing
/// analysis, and stock production plan.
@immutable
final class RecipeSnapshot {
  const RecipeSnapshot({
    required this.recipe,
    required this.workspace,
    required this.cost,
    required this.productionPlan,
    required this.priceAnalysis,
  });

  final Recipe recipe;
  final Workspace workspace;
  final RecipeCost cost;
  final ProductionPlan productionPlan;
  final PriceAnalysis? priceAnalysis;

  /// Effective target food cost % for [recipe] (custom override or workspace
  /// default).
  Percentage get effectiveTargetFoodCost =>
      recipe.effectiveTargetFoodCost(workspace.targetFoodCost);

  /// Whether [recipe] overrides the workspace default target food cost %.
  bool get hasCustomTargetFoodCost => recipe.targetFoodCost != null;

  /// Whether at least one ingredient in [recipe] has tracked stock from
  /// Purchases.
  bool get hasTrackedStock =>
      productionPlan.ingredients.any((item) => !item.availableEp.isZero);
}

/// Derives [RecipeSnapshot] for the recipe with the given id using pure domain
/// calculators in `scandaglio_core`.
final ProviderFamily<RecipeSnapshot?, String> recipeSnapshotProvider =
    Provider.family<RecipeSnapshot?, String>((
      ref,
      recipeId,
    ) {
      final workspace = ref.watch(workspaceProvider).asData?.value;
      final recipes = ref.watch(recipesProvider).asData?.value;
      if (workspace == null || recipes == null) return null;

      final recipe = recipes.where((r) => r.id == recipeId).firstOrNull;
      if (recipe == null) return null;

      final ingredientsById =
          ref.watch(allIngredientsMapProvider).asData?.value ?? const {};
      final apUnitCosts = ref.watch(apUnitCostsProvider);
      final availableEp = ref.watch(availableEpStockProvider);

      final cost = ref
          .watch(recipeCostCalculatorProvider)
          .calculate(
            recipe: recipe,
            ingredientsById: ingredientsById,
            apUnitCosts: apUnitCosts,
            qFactor: recipe.qFactor ?? workspace.defaultQFactor,
            currency: workspace.currency,
          );
      final plan = ref
          .watch(portionPlannerProvider)
          .plan(
            recipe: recipe,
            availableEp: availableEp,
            ingredientsById: ingredientsById,
          );
      final menuPrice = recipe.menuPrice;
      final analysis = menuPrice == null
          ? null
          : ref
                .watch(priceAnalyzerProvider)
                .analyze(
                  costPerPortion: cost.perPortion,
                  menuPrice: menuPrice,
                  vatRate: workspace.vatRate,
                )
                .valueOrNull;

      return RecipeSnapshot(
        recipe: recipe,
        workspace: workspace,
        cost: cost,
        productionPlan: plan,
        priceAnalysis: analysis,
      );
    });
