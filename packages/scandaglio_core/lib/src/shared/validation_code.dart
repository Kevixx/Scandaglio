/// Locale-independent validation error codes, localized by the UI.
enum ValidationCode {
  /// A name is required.
  nameRequired,

  /// Yield must be greater than 0 % and at most 100 %.
  yieldOutOfRange,

  /// Portions must be at least 1.
  portionsTooSmall,

  /// At least one line is required.
  linesRequired,

  /// A quantity must be greater than zero.
  quantityNotPositive,

  /// A price must not be negative.
  priceNegative,

  /// A line references an ingredient that does not exist.
  unknownIngredient,

  /// A line unit does not match the ingredient's dimension.
  unitDimensionMismatch,

  /// A percentage is outside its allowed range.
  percentageOutOfRange,

  /// An amount uses a different currency than the workspace.
  currencyMismatch,

  /// A currency code must be three letters (ISO 4217).
  currencyInvalid,

  /// A density (g/ml) or weight per piece (g/pc) must be greater than zero.
  conversionFactorNotPositive,
}
