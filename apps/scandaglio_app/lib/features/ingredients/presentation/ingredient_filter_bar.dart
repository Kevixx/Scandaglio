import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Search bar and category/supplier facet filters for the Ingredients catalog
/// (US-105).
class IngredientFilterBar extends StatelessWidget {
  const IngredientFilterBar({
    required this.searchController,
    required this.query,
    required this.categories,
    required this.suppliers,
    required this.shownCount,
    required this.totalCount,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onSupplierChanged,
    required this.onClearAll,
    super.key,
  });

  final TextEditingController searchController;
  final IngredientQuery query;
  final List<String> categories;
  final List<String> suppliers;
  final int shownCount;
  final int totalCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onSupplierChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final activeCategory = categories.contains(query.category)
        ? query.category
        : null;
    final activeSupplier = suppliers.contains(query.supplier)
        ? query.supplier
        : null;

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText: l10n.ingredientsSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: query.searchText.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.ingredientsSearchClearTooltip,
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                            icon: Semantics(
                              label: l10n.ingredientsSearchClearTooltip,
                              child: const Icon(Icons.close_rounded, size: 18),
                            ),
                          ),
                  ),
                ),
              ),
              if (categories.isNotEmpty)
                SizedBox(
                  width: 210,
                  child: AppSelectField<String?>(
                    label: l10n.ingredientsFilterCategoryLabel,
                    value: activeCategory,
                    options: [
                      SelectOption<String?>(
                        value: null,
                        label: l10n.ingredientsFilterAllCategories,
                      ),
                      for (final cat in categories)
                        SelectOption<String?>(value: cat, label: cat),
                    ],
                    onChanged: onCategoryChanged,
                  ),
                ),
              if (suppliers.isNotEmpty)
                SizedBox(
                  width: 220,
                  child: AppSelectField<String?>(
                    label: l10n.ingredientsFilterSupplierLabel,
                    value: activeSupplier,
                    options: [
                      SelectOption<String?>(
                        value: null,
                        label: l10n.ingredientsFilterAllSuppliers,
                      ),
                      for (final supplier in suppliers)
                        SelectOption<String?>(value: supplier, label: supplier),
                    ],
                    onChanged: onSupplierChanged,
                  ),
                ),
            ],
          ),
          if (!query.isEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.ingredientsFilterResultsCount(shownCount, totalCount),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: onClearAll,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: Text(l10n.ingredientsFilterClearAll),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
