import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/app/sample_data_seeder.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_card.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_editor_card.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_filter_bar.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/confirm_delete_dialog.dart';
import 'package:scandaglio_app/shared/widgets/empty_state_view.dart';
import 'package:scandaglio_app/shared/widgets/info_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Ingredients catalog screen with inline create/edit cards and search/filter
/// controls (US-101, US-102, US-104, US-105).
class IngredientsScreen extends ConsumerStatefulWidget {
  const IngredientsScreen({super.key});

  @override
  ConsumerState<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends ConsumerState<IngredientsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  IngredientQuery _query = IngredientQuery.empty;
  bool _creating = false;
  String? _editingId;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final ingredientsAsync = ref.watch(ingredientsProvider);
    final purchases = ref.watch(purchasesProvider).asData?.value ?? const [];
    final apUnitCosts = ref.watch(apUnitCostsProvider);
    final stock = ref.watch(availableEpStockProvider);
    final filter = ref.watch(ingredientFilterProvider);
    final suppliersByIngredient = ref.watch(suppliersByIngredientProvider);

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
        label: Text(l10n.ingredientsAddButton),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: isCompact
            ? MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Text(
                  l10n.ingredientsTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text(l10n.ingredientsTitle),
        actions: isCompact
            ? [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: addButton,
                ),
              ]
            : [addButton],
      ),
      body: ingredientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.commonErrorGeneric)),
        data: (ingredients) {
          if (ingredients.isEmpty && !_creating) {
            return EmptyStateView(
              icon: Icons.kitchen_outlined,
              title: l10n.ingredientsEmptyTitle,
              body: l10n.ingredientsEmptyBody,
              primaryAction: FilledButton.icon(
                onPressed: _startCreate,
                icon: const Icon(Icons.add),
                label: Text(l10n.ingredientsAddButton),
              ),
              secondaryAction: OutlinedButton.icon(
                onPressed: () => _loadSample(context, l10n),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l10n.commonLoadSample),
              ),
            );
          }

          final categories = filter.distinctCategories(ingredients);
          final suppliers = filter.distinctSuppliers(purchases);
          final effectiveQuery = _query.copyWith(
            clearCategory:
                _query.category != null &&
                !categories.contains(_query.category),
            clearSupplier:
                _query.supplier != null && !suppliers.contains(_query.supplier),
          );
          final filtered = filter.apply(
            ingredients: ingredients,
            query: effectiveQuery,
            suppliersByIngredient: suppliersByIngredient,
          );

          return Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsetsDirectional.all(16),
                children: [
                  if (_creating) ...[
                    IngredientEditorCard(
                      key: const ValueKey('create-ingredient'),
                      onSaved: (_) => setState(() => _creating = false),
                      onCancel: () => setState(() => _creating = false),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (ingredients.isNotEmpty) ...[
                    InfoBanner(message: l10n.ingredientsHintBanner),
                    const SizedBox(height: 12),
                    IngredientFilterBar(
                      searchController: _searchController,
                      query: effectiveQuery,
                      categories: categories,
                      suppliers: suppliers,
                      shownCount: filtered.length,
                      totalCount: ingredients.length,
                      onSearchChanged: (text) => setState(
                        () => _query = _query.copyWith(searchText: text),
                      ),
                      onCategoryChanged: (category) => setState(
                        () => _query = _query.copyWith(
                          category: category,
                          clearCategory: category == null,
                        ),
                      ),
                      onSupplierChanged: (supplier) => setState(
                        () => _query = _query.copyWith(
                          supplier: supplier,
                          clearSupplier: supplier == null,
                        ),
                      ),
                      onClearAll: _clearFilters,
                    ),
                    const SizedBox(height: 12),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 24),
                        child: EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: l10n.ingredientsFilterEmptyTitle,
                          body: l10n.ingredientsFilterEmptyBody,
                          primaryAction: OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.filter_alt_off_outlined),
                            label: Text(l10n.ingredientsFilterClearAll),
                          ),
                        ),
                      )
                    else
                      for (final item in filtered) ...[
                        if (_editingId == item.id)
                          IngredientEditorCard(
                            key: ValueKey('edit-ingredient-${item.id}'),
                            initial: item,
                            onSaved: (_) => setState(() => _editingId = null),
                            onCancel: () => setState(() => _editingId = null),
                          )
                        else
                          IngredientCard(
                            ingredient: item,
                            apUnitCost: apUnitCosts[item.id],
                            availableEp: stock[item.id],
                            suppliers:
                                suppliersByIngredient[item.id] ?? const {},
                            onEdit: () => setState(() {
                              _creating = false;
                              _editingId = item.id;
                            }),
                            onDelete: () => _delete(context, l10n, item),
                          ),
                        const SizedBox(height: 10),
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

  void _clearFilters() {
    _searchController.clear();
    setState(() => _query = IngredientQuery.empty);
  }

  Future<void> _delete(
    BuildContext context,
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
    if (result case Ok<Ingredient>()) {
      if (_editingId == item.id) {
        setState(() => _editingId = null);
      }
      return;
    }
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
    AppLocalizations l10n,
  ) async {
    await SampleDataSeeder(ref).seedCarbonara(l10n);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.commonSampleLoaded)));
  }
}
