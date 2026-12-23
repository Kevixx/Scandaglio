import 'package:scandaglio_core/src/purchases/purchase.dart';

/// Write access to purchases.
abstract interface class PurchaseWriter {
  /// Inserts or replaces [purchase] together with its lines.
  Future<void> save(Purchase purchase);
}
