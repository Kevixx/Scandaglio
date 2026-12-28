import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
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

    final p = AppPalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 560;
    final aiButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: p.accent,
      backgroundColor: p.accentSoft,
      side: BorderSide(color: p.accent.withValues(alpha: 0.45), width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: isCompact
          ? const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 8)
          : const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
      minimumSize: const Size(48, 42),
    );
    final addButtonStyle = isCompact
        ? FilledButton.styleFrom(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            minimumSize: const Size(48, 42),
          )
        : null;
    final actions = [
      Padding(
        padding: EdgeInsetsDirectional.only(end: isCompact ? 8 : 14),
        child: Tooltip(
          message: l10n.recipesAiDraftButton,
          child: OutlinedButton.icon(
            style: aiButtonStyle,
            onPressed: () => _draftWithAi(context),
            icon: Icon(
              Icons.auto_awesome_rounded,
              size: isCompact ? 17 : 18,
            ),
            label: Text(
              isCompact ? l10n.recipesAiShortButton : l10n.recipesAiDraftButton,
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: FilledButton.icon(
          style: addButtonStyle,
          onPressed: () => _createRecipe(context),
          icon: Icon(Icons.add, size: isCompact ? 18 : 20),
          label: Text(l10n.recipesAddButton),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: isCompact
            ? MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Text(
                  l10n.navRecipes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text(l10n.recipesTitle),
        actions: isCompact
            ? [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                ),
              ]
            : actions,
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
