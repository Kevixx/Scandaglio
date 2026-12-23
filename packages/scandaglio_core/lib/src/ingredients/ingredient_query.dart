import 'package:meta/meta.dart';

/// Search and filter criteria for the ingredients catalog (US-105).
@immutable
final class IngredientQuery {
  /// Creates a query; omitted criteria match all ingredients.
  const IngredientQuery({
    this.searchText = '',
    this.category,
    this.supplier,
  });

  /// Empty query matching every ingredient.
  static const IngredientQuery empty = IngredientQuery();

  /// Case-insensitive substring matched against name, category, or supplier.
  final String searchText;

  /// Optional exact (case-insensitive) category filter.
  final String? category;

  /// Optional exact (case-insensitive) supplier filter.
  final String? supplier;

  /// Whether no search term or facet filter is active.
  bool get isEmpty =>
      searchText.trim().isEmpty && category == null && supplier == null;

  /// Returns a copy with updated criteria. Pass `clearCategory` or
  /// `clearSupplier` to reset a facet to `null`.
  IngredientQuery copyWith({
    String? searchText,
    String? category,
    bool clearCategory = false,
    String? supplier,
    bool clearSupplier = false,
  }) => IngredientQuery(
    searchText: searchText ?? this.searchText,
    category: clearCategory ? null : (category ?? this.category),
    supplier: clearSupplier ? null : (supplier ?? this.supplier),
  );

  @override
  bool operator ==(Object other) =>
      other is IngredientQuery &&
      other.searchText == searchText &&
      other.category == category &&
      other.supplier == supplier;

  @override
  int get hashCode => Object.hash(searchText, category, supplier);
}
