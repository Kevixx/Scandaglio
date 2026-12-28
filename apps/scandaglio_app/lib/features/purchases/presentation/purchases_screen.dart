import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/sample_data_seeder.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_card.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_form_dialog.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/empty_state_view.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Purchases / shopping lists screen (US-201, US-202).
class PurchasesScreen extends ConsumerWidget {
  const PurchasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final purchasesAsync = ref.watch(purchasesProvider);
    final ingredientsById =
        ref.watch(allIngredientsMapProvider).asData?.value ?? const {};

    final isCompact = MediaQuery.sizeOf(context).width < 560;
    final addButton = Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: FilledButton.icon(
        style: isCompact
            ? FilledButton.styleFrom(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(48, 42),
              )
            : null,
        onPressed: () => showPurchaseFormDialog(context),
        icon: Icon(Icons.add, size: isCompact ? 18 : 20),
        label: Text(l10n.purchasesAddButton),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: isCompact
            ? MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Text(
                  l10n.navPurchases,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text(l10n.purchasesTitle),
        actions: isCompact
            ? [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: addButton,
                ),
              ]
            : [addButton],
      ),
      body: purchasesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorGeneric)),
        data: (purchases) {
          if (purchases.isEmpty) {
            return EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: l10n.purchasesEmptyTitle,
              body: l10n.purchasesEmptyBody,
              primaryAction: FilledButton.icon(
                onPressed: () => showPurchaseFormDialog(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.purchasesAddButton),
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
                  InfoBanner(message: l10n.purchasesHintBanner),
                  const SizedBox(height: 12),
                  for (final purchase in purchases) ...[
                    PurchaseCard(
                      purchase: purchase,
                      ingredientsById: ingredientsById,
                      onEdit: () =>
                          showPurchaseFormDialog(context, initial: purchase),
                      onDelete: () => _delete(context, ref, l10n, purchase),
                    ),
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

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    Purchase purchase,
  ) async {
    final label = purchase.supplier.isEmpty
        ? l10n.purchasesDefaultSupplier
        : purchase.supplier;
    final confirmed = await showConfirmDeleteDialog(context, itemName: label);
    if (!confirmed) return;
    await ref.read(deletePurchaseProvider)(purchase.id);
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
