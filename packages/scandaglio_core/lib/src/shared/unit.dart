import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';

/// A unit of measure. [code] is locale-independent and is what gets stored;
/// the UI localizes display names.
enum Unit {
  /// Gram (base unit of mass).
  gram('g', Dimension.mass, '1'),

  /// Kilogram.
  kilogram('kg', Dimension.mass, '1000'),

  /// Millilitre (base unit of volume).
  millilitre('ml', Dimension.volume, '1'),

  /// Centilitre.
  centilitre('cl', Dimension.volume, '10'),

  /// Decilitre.
  decilitre('dl', Dimension.volume, '100'),

  /// Litre.
  litre('l', Dimension.volume, '1000'),

  /// Single piece (base unit of count).
  piece('pc', Dimension.count, '1'),

  /// Dozen (12 pieces).
  dozen('dz', Dimension.count, '12');

  const Unit(this.code, this.dimension, this._factorToBase);

  /// Stable storage code, e.g. `kg`.
  final String code;

  /// Dimension this unit measures.
  final Dimension dimension;

  final String _factorToBase;

  /// How many base units one of this unit is (kg → 1000).
  Decimal get factorToBase => Decimal.parse(_factorToBase);

  /// Parses a stored [code]; returns `null` when unknown.
  static Unit? tryParse(String code) {
    for (final unit in values) {
      if (unit.code == code) return unit;
    }
    return null;
  }
}
