import 'package:decimal/decimal.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/quantity.dart';

/// Direct purchase-line input supporting either an existing ingredient (by
/// [ingredientId] or case-insensitive [ingredientName]) or a brand-new
/// ingredient name that will be created automatically in the pantry.
@immutable
final class QuickPurchaseLineInput {
  /// Creates a direct purchase-line input.
  const QuickPurchaseLineInput({
    required this.ingredientName,
    required this.packCount,
    required this.packSize,
    required this.totalPrice,
    this.id,
    this.ingredientId,
  });

  /// Existing line id when editing a purchase.
  final String? id;

  /// Optional id of an already-selected existing ingredient.
  final String? ingredientId;

  /// Ingredient name (matched case-insensitively or auto-created if new).
  final String ingredientName;

  /// Number of packs purchased (`> 0`).
  final Decimal packCount;

  /// Quantity per pack (`> 0`).
  final Quantity packSize;

  /// Total price paid for all packs on this line (`>= 0`).
  final Money totalPrice;
}
