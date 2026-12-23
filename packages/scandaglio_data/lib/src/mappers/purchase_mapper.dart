import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';

/// Maps between purchase Drift rows and [Purchase] domain entities.
final class PurchaseMapper {
  const PurchaseMapper();

  Purchase toDomain(
    PurchasesTableData header,
    List<PurchaseLinesTableData> lineRows,
  ) => Purchase(
    id: header.id,
    workspaceId: header.workspaceId,
    purchasedAt: DateTime.parse(header.purchasedAt).toUtc(),
    currency: header.currency,
    supplier: header.supplier,
    note: header.note,
    lines: [for (final row in lineRows) _lineToDomain(row)],
    createdAt: DateTime.parse(header.createdAt).toUtc(),
    updatedAt: DateTime.parse(header.updatedAt).toUtc(),
    deletedAt: header.deletedAt == null
        ? null
        : DateTime.parse(header.deletedAt!).toUtc(), // Checked non-null above.
  );

  PurchasesTableCompanion toHeaderCompanion(Purchase purchase) =>
      PurchasesTableCompanion(
        id: Value(purchase.id),
        workspaceId: Value(purchase.workspaceId),
        purchasedAt: Value(purchase.purchasedAt.toUtc().toIso8601String()),
        currency: Value(purchase.currency),
        supplier: Value(purchase.supplier),
        note: Value(purchase.note),
        createdAt: Value(purchase.createdAt.toUtc().toIso8601String()),
        updatedAt: Value(purchase.updatedAt.toUtc().toIso8601String()),
        deletedAt: Value(purchase.deletedAt?.toUtc().toIso8601String()),
      );

  List<PurchaseLinesTableCompanion> toLineCompanions(Purchase purchase) {
    final createdIso = purchase.createdAt.toUtc().toIso8601String();
    final updatedIso = purchase.updatedAt.toUtc().toIso8601String();
    return [
      for (var i = 0; i < purchase.lines.length; i++)
        PurchaseLinesTableCompanion(
          id: Value(purchase.lines[i].id),
          workspaceId: Value(purchase.workspaceId),
          purchaseId: Value(purchase.id),
          ingredientId: Value(purchase.lines[i].ingredientId),
          position: Value(i),
          packCount: Value(purchase.lines[i].packCount.toString()),
          packSizeAmount: Value(purchase.lines[i].packSize.amount.toString()),
          packSizeUnit: Value(purchase.lines[i].packSize.unit.code),
          totalPriceAmount: Value(
            purchase.lines[i].totalPrice.amount.toString(),
          ),
          currency: Value(purchase.lines[i].totalPrice.currency),
          createdAt: Value(createdIso),
          updatedAt: Value(updatedIso),
          deletedAt: const Value(null),
        ),
    ];
  }

  PurchaseLine _lineToDomain(PurchaseLinesTableData row) {
    final unit = Unit.tryParse(row.packSizeUnit);
    if (unit == null) {
      throw FormatException('Unknown unit code: ${row.packSizeUnit}');
    }
    return PurchaseLine(
      id: row.id,
      ingredientId: row.ingredientId,
      packCount: Decimal.parse(row.packCount),
      packSize: Quantity(Decimal.parse(row.packSizeAmount), unit),
      totalPrice: Money(Decimal.parse(row.totalPriceAmount), row.currency),
    );
  }
}
