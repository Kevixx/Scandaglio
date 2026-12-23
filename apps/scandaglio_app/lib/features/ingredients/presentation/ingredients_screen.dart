import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/sample_data_seeder.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_card.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_form_dialog.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/empty_state_view.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Ingredients catalog screen (US-101, US-102).
class IngredientsScreen extends ConsumerWidget {
  const IngredientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final ingredientsAsync = ref.watch(ingredientsProvider);
    final apUnitCosts = ref.watch(apUnitCostsProvider);
    final stock = ref.watch(availableEpStockProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ingredientsTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton.icon(
              onPressed: () => showIngredientFormDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.ingredientsAddButton),
            ),
          ),
        ],
      ),
      body: ingredientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorGeneric)),
        data: (ingredients) {
          if (ingredients.isEmpty) {
            return EmptyStateView(
              icon: Icons.kitchen_outlined,
              title: l10n.ingredientsEmptyTitle,
              body: l10n.ingredientsEmptyBody,
              primaryAction: FilledButton.icon(
                onPressed: () => showIngredientFormDialog(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.ingredientsAddButton),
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
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  InfoBanner(message: l10n.ingredientsHintBanner),
                  const SizedBox(height: 12),
                  for (final item in ingredients) ...[
                    IngredientCard(
                      ingredient: item,
                      apUnitCost: apUnitCosts[item.id],
                      availableEp: stock[item.id],
                      onEdit: () =>
                          showIngredientFormDialog(context, initial: item),
                      onDelete: () => _delete(context, ref, l10n, item),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Ingredient item,
  ) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      itemName: item.name,
    );
    if (!confirmed) return;
    final result = await ref.read(deleteIngredientProvider)(item.id);
    if (!context.mounted) return;
    if (result case Err<Ingredient>(:final failure)) {
      final messages = DomainLocalizer(l10n).failureMessages(failure);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.commonDeleteConfirmTitle(item.name)),
          content: Text(messages.join(' ')),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonOk),
            ),
          ],
        ),
      );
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
