import 'package:scandaglio_core/src/shared/unit.dart';

/// Physical dimension of a quantity. Quantities can only be converted
/// within the same dimension.
enum Dimension {
  /// Weight, stored in grams.
  mass,

  /// Volume, stored in millilitres.
  volume,

  /// Pieces, stored as single pieces.
  count;

  /// The unit every quantity of this dimension is stored in.
  Unit get baseUnit => switch (this) {
    Dimension.mass => Unit.gram,
    Dimension.volume => Unit.millilitre,
    Dimension.count => Unit.piece,
  };

  /// All units belonging to this dimension.
  List<Unit> get units =>
      Unit.values.where((unit) => unit.dimension == this).toList();

  /// Parses a stored [name]; returns `null` when unknown.
  static Dimension? tryParse(String name) {
    for (final dimension in values) {
      if (dimension.name == name) return dimension;
    }
    return null;
  }
}
