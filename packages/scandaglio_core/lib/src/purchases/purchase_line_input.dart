import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// User input for one purchase line, before ids are assigned.
@immutable
final class PurchaseLineInput {
  /// Creates the input; pass [id] when editing an existing line.
  const PurchaseLineInput({
    required this.ingredientId,
    required this.packCount,
    required this.packSize,
    required this.totalPrice,
    this.id,
  });

  /// Existing line id, or `null` for a new line.
  final String? id;

  /// The purchased ingredient.
  final String ingredientId;

  /// Number of packs.
  final Decimal packCount;

  /// Size of one pack.
  final Quantity packSize;

  /// Price paid for the whole line.
  final Money totalPrice;
}
