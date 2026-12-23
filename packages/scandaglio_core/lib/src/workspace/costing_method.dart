/// How an ingredient's unit cost is derived from its purchases (US-205).
enum CostingMethod {
  /// Price of the most recent purchase.
  lastPrice,

  /// Total spent ÷ total quantity across all purchases.
  weightedAverage;

  /// Parses a stored [name]; returns `null` when unknown.
  static CostingMethod? tryParse(String name) {
    for (final method in values) {
      if (method.name == name) return method;
    }
    return null;
  }
}
