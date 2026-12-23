import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/costing_tab.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_tab.dart';
import 'package:scandaglio_app/features/production/presentation/production_tab.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_form_dialog.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Tabbed detail view for a single recipe: Cost & scaling, Pricing & margin,
/// and Stock & leftovers.
class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({required this.recipeId, super.key});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final snapshot = ref.watch(recipeSnapshotProvider(recipeId));

    if (snapshot == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.recipesDetailNotFound)),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(snapshot.recipe.name),
          actions: [
            IconButton(
              tooltip: l10n.commonEdit,
              onPressed: () =>
                  showRecipeFormDialog(context, initial: snapshot.recipe),
              icon: Semantics(
                label: l10n.commonEdit,
                child: const Icon(Icons.edit_outlined),
              ),
            ),
            IconButton(
              tooltip: l10n.commonDelete,
              onPressed: () => _delete(context, ref, snapshot.recipe),
              icon: Semantics(
                label: l10n.commonDelete,
                child: const Icon(Icons.delete_outline),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.calculate_outlined),
                text: l10n.recipesTabCosting,
              ),
              Tab(
                icon: const Icon(Icons.sell_outlined),
                text: l10n.recipesTabPricing,
              ),
              Tab(
                icon: const Icon(Icons.inventory_2_outlined),
                text: l10n.recipesTabProduction,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            CostingTab(snapshot: snapshot),
            PricingTab(snapshot: snapshot),
            ProductionTab(snapshot: snapshot),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Recipe recipe,
  ) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      itemName: recipe.name,
    );
    if (!confirmed) return;
    await ref.read(deleteRecipeProvider)(recipe.id);
    if (context.mounted) context.go('/recipes');
  }
}
