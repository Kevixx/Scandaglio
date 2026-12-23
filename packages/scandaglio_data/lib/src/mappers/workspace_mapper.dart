import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';

/// Maps between [WorkspacesTableData] rows and [Workspace] domain entities.
final class WorkspaceMapper {
  const WorkspaceMapper();

  Workspace toDomain(WorkspacesTableData row) {
    final method = CostingMethod.tryParse(row.costingMethod);
    if (method == null) {
      throw FormatException('Unknown costing method: ${row.costingMethod}');
    }
    return Workspace(
      id: row.id,
      name: row.name,
      currency: row.currency,
      vatRate: Percentage.fromFraction(Decimal.parse(row.vatRate)),
      targetFoodCost: Percentage.fromFraction(
        Decimal.parse(row.targetFoodCost),
      ),
      defaultQFactor: Percentage.fromFraction(
        Decimal.parse(row.defaultQFactor),
      ),
      costingMethod: method,
      createdAt: DateTime.parse(row.createdAt).toUtc(),
      updatedAt: DateTime.parse(row.updatedAt).toUtc(),
    );
  }

  WorkspacesTableCompanion toCompanion(Workspace workspace) =>
      WorkspacesTableCompanion(
        id: Value(workspace.id),
        name: Value(workspace.name),
        currency: Value(workspace.currency),
        vatRate: Value(workspace.vatRate.fraction.toString()),
        targetFoodCost: Value(workspace.targetFoodCost.fraction.toString()),
        defaultQFactor: Value(workspace.defaultQFactor.fraction.toString()),
        costingMethod: Value(workspace.costingMethod.name),
        createdAt: Value(workspace.createdAt.toUtc().toIso8601String()),
        updatedAt: Value(workspace.updatedAt.toUtc().toIso8601String()),
      );
}
