import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/purchases/purchase_line.dart';
import 'package:scandaglio_core/src/shared/list_equality.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// A shopping trip / supplier delivery with its priced lines.
@immutable
final class Purchase {
  /// Creates a purchase.
  Purchase({
    required this.id,
    required this.workspaceId,
    required this.purchasedAt,
    required this.currency,
    required List<PurchaseLine> lines,
    required this.createdAt,
    required this.updatedAt,
    this.supplier = '',
    this.note = '',
    this.deletedAt,
  }) : lines = List.unmodifiable(lines);

  /// UUID v7.
  final String id;

  /// Workspace (restaurant) this purchase belongs to.
  final String workspaceId;

  /// When the goods were bought (UTC).
  final DateTime purchasedAt;

  /// ISO 4217 currency of every line.
  final String currency;

  /// Supplier name; empty when not set.
  final String supplier;

  /// Free-text note; empty when not set.
  final String note;

  /// Priced lines (unmodifiable).
  final List<PurchaseLine> lines;

  /// Creation instant (UTC).
  final DateTime createdAt;

  /// Last update instant (UTC).
  final DateTime updatedAt;

  /// Soft-delete instant (UTC); `null` while active.
  final DateTime? deletedAt;

  /// Whether this purchase has been deleted (soft-deleted).
  bool get isDeleted => deletedAt != null;

  /// Sum of every line price.
  Money get total => lines.fold(
    Money.zero(currency),
    (sum, line) => sum + line.totalPrice,
  );

  /// A copy deleted at [at].
  Purchase markDeleted(DateTime at) => Purchase(
    id: id,
    workspaceId: workspaceId,
    purchasedAt: purchasedAt,
    currency: currency,
    supplier: supplier,
    note: note,
    lines: lines,
    createdAt: createdAt,
    updatedAt: at,
    deletedAt: at,
  );

  @override
  bool operator ==(Object other) =>
      other is Purchase &&
      other.id == id &&
      other.workspaceId == workspaceId &&
      other.purchasedAt == purchasedAt &&
      other.currency == currency &&
      other.supplier == supplier &&
      other.note == note &&
      kListEquality.equals(other.lines, lines) &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    workspaceId,
    purchasedAt,
    currency,
    supplier,
    note,
    kListEquality.hash(lines),
    createdAt,
    updatedAt,
    deletedAt,
  );
}
