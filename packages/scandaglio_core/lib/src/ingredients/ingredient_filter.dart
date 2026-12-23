import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_query.dart';
import 'package:scandaglio_core/src/purchases/purchase.dart';

/// Pure-Dart search and facet filtering for ingredients by name, category,
/// and purchase supplier (US-105).
final class IngredientFilter {
  /// Creates the filter service.
  const IngredientFilter();

  /// Maps each ingredient id to the set of supplier names from active
  /// (non-deleted) purchases where it was bought.
  Map<String, Set<String>> suppliersByIngredient(
    Iterable<Purchase> purchases,
  ) {
    final result = <String, Set<String>>{};
    for (final purchase in purchases) {
      if (purchase.isDeleted) continue;
      final supplier = purchase.supplier.trim();
      if (supplier.isEmpty) continue;
      for (final line in purchase.lines) {
        result.putIfAbsent(line.ingredientId, () => <String>{}).add(supplier);
      }
    }
    return {
      for (final entry in result.entries)
        entry.key: Set.unmodifiable(entry.value),
    };
  }

  /// Distinct non-empty categories across active [ingredients], sorted
  /// case-insensitively.
  List<String> distinctCategories(Iterable<Ingredient> ingredients) {
    final seen = <String, String>{};
    for (final ingredient in ingredients) {
      if (ingredient.isDeleted) continue;
      final category = ingredient.category.trim();
      if (category.isEmpty) continue;
      seen.putIfAbsent(category.toLowerCase(), () => category);
    }
    return _sortedValues(seen.values);
  }

  /// Distinct non-empty supplier names across active [purchases], sorted
  /// case-insensitively.
  List<String> distinctSuppliers(Iterable<Purchase> purchases) {
    final seen = <String, String>{};
    for (final purchase in purchases) {
      if (purchase.isDeleted) continue;
      final supplier = purchase.supplier.trim();
      if (supplier.isEmpty) continue;
      seen.putIfAbsent(supplier.toLowerCase(), () => supplier);
    }
    return _sortedValues(seen.values);
  }

  /// Filters [ingredients] according to [query], preserving input order.
  List<Ingredient> apply({
    required Iterable<Ingredient> ingredients,
    required IngredientQuery query,
    Map<String, Set<String>> suppliersByIngredient = const {},
  }) {
    final needle = query.searchText.trim().toLowerCase();
    final categoryFilter = query.category?.trim().toLowerCase();
    final supplierFilter = query.supplier?.trim().toLowerCase();

    return [
      for (final ingredient in ingredients)
        if (_matches(
          ingredient: ingredient,
          needle: needle,
          categoryFilter: categoryFilter,
          supplierFilter: supplierFilter,
          suppliers: suppliersByIngredient[ingredient.id] ?? const <String>{},
        ))
          ingredient,
    ];
  }

  bool _matches({
    required Ingredient ingredient,
    required String needle,
    required String? categoryFilter,
    required String? supplierFilter,
    required Set<String> suppliers,
  }) {
    if (categoryFilter != null &&
        ingredient.category.trim().toLowerCase() != categoryFilter) {
      return false;
    }
    if (supplierFilter != null &&
        !suppliers.any((s) => s.toLowerCase() == supplierFilter)) {
      return false;
    }
    if (needle.isEmpty) return true;
    if (ingredient.name.toLowerCase().contains(needle)) return true;
    if (ingredient.category.toLowerCase().contains(needle)) return true;
    return suppliers.any((s) => s.toLowerCase().contains(needle));
  }

  List<String> _sortedValues(Iterable<String> values) {
    final list = values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return List.unmodifiable(list);
  }
}
