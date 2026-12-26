import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/sample_data_seeder.dart';
import 'package:scandaglio_app/features/ai/presentation/ai_recipe_assistant_dialog.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_form_dialog.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_list_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/empty_state_view.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_logo.dart';

/// Main Recipes & plate costing list screen (US-301, US-401).
class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final recipesAsync = ref.watch(recipesProvider);
    // Keep workspace and costing streams warm before recipe items render.
    ref
      ..watch(workspaceProvider)
      ..watch(allIngredientsMapProvider)
      ..watch(purchasesProvider);

    final isCompact = MediaQuery.sizeOf(context).width < 560;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recipesTitle),
        actions: [
          if (isCompact)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: IconButton(
                tooltip: l10n.recipesAiDraftButton,
                onPressed: () => _draftWithAi(context),
                icon: const Icon(Icons.auto_awesome_outlined),
              ),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: OutlinedButton.icon(
                onPressed: () => _draftWithAi(context),
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(l10n.recipesAiDraftButton),
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton.icon(
              onPressed: () => _createRecipe(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.recipesAddButton),
            ),
          ),
        ],
      ),
      body: recipesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorGeneric)),
        data: (recipes) {
          if (recipes.isEmpty) {
            return EmptyStateView(
              icon: Icons.menu_book_outlined,
              leading: const ScandaglioLogo(size: 56),
              title: l10n.recipesEmptyTitle,
              body: l10n.recipesEmptyBody,
              primaryAction: FilledButton.icon(
                onPressed: () => _createRecipe(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.recipesAddButton),
              ),
              secondaryAction: OutlinedButton.icon(
                onPressed: () => _loadSample(context, ref, l10n),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l10n.commonLoadSample),
              ),
            );
          }

          return Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: ListView(
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  InfoBanner(message: l10n.recipesHintBanner),
                  const SizedBox(height: 12),
                  for (final recipe in recipes) ...[
                    _RecipeCardTile(recipeId: recipe.id),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _createRecipe(BuildContext context) async {
    final created = await showRecipeFormDialog(context);
    if (created != null && context.mounted) {
      context.go('/recipes/${created.id}');
    }
  }

  Future<void> _draftWithAi(BuildContext context) async {
    final draft = await showAiRecipeAssistantDialog(context);
    if (draft == null || !context.mounted) return;
    final created = await showRecipeFormDialog(context, aiDraft: draft);
    if (created != null && context.mounted) {
      context.go('/recipes/${created.id}');
    }
  }

  Future<void> _loadSample(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    await SampleDataSeeder(ref).seedCarbonara(l10n);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.commonSampleLoaded)));
  }
}

class _RecipeCardTile extends ConsumerWidget {
  const _RecipeCardTile({required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(recipeSnapshotProvider(recipeId));
    if (snapshot == null) return const SizedBox.shrink();
    return RecipeListCard(
      snapshot: snapshot,
      onTap: () => context.go('/recipes/$recipeId'),
    );
  }
}
