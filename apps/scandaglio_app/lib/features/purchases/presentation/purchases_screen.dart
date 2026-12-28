import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/sample_data_seeder.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_card.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_editor_card.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/empty_state_view.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Purchases / shopping lists screen with inline create and in-place edit
/// cards (US-201, US-202).
class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key});

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _creating = false;
  String? _editingId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        onPressed: _startCreate,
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
          if (purchases.isEmpty && !_creating) {
            return EmptyStateView(
              icon: Icons.shopping_cart_outlined,
              title: l10n.purchasesEmptyTitle,
              body: l10n.purchasesEmptyBody,
              primaryAction: FilledButton.icon(
                onPressed: _startCreate,
                icon: const Icon(Icons.add),
                label: Text(l10n.purchasesAddButton),
              ),
              secondaryAction: OutlinedButton.icon(
                onPressed: () => _loadSample(context, l10n),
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
                controller: _scrollController,
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  if (_creating) ...[
                    PurchaseEditorCard(
                      key: const ValueKey('create-purchase'),
                      onSaved: (_) => setState(() => _creating = false),
                      onCancel: () => setState(() => _creating = false),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (purchases.isNotEmpty) ...[
                    InfoBanner(message: l10n.purchasesHintBanner),
                    const SizedBox(height: 12),
                    for (final purchase in purchases) ...[
                      if (_editingId == purchase.id)
                        PurchaseEditorCard(
                          key: ValueKey('edit-purchase-${purchase.id}'),
                          initial: purchase,
                          onSaved: (_) => setState(() => _editingId = null),
                          onCancel: () => setState(() => _editingId = null),
                        )
                      else
                        PurchaseCard(
                          purchase: purchase,
                          ingredientsById: ingredientsById,
                          onEdit: () => setState(() {
                            _creating = false;
                            _editingId = purchase.id;
                          }),
                          onDelete: () => _delete(context, l10n, purchase),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _startCreate() {
    setState(() {
      _creating = true;
      _editingId = null;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    AppLocalizations l10n,
    Purchase purchase,
  ) async {
    final label = purchase.supplier.isEmpty
        ? l10n.purchasesDefaultSupplier
        : purchase.supplier;
    final confirmed = await showConfirmDeleteDialog(context, itemName: label);
    if (!confirmed) return;
    await ref.read(deletePurchaseProvider)(purchase.id);
    if (mounted && _editingId == purchase.id) {
      setState(() => _editingId = null);
    }
  }

  Future<void> _loadSample(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    await SampleDataSeeder(ref).seedCarbonara(l10n);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.commonSampleLoaded)));
  }
}
