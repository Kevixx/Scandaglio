import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';

/// Maps between [IngredientsTableData] rows and [Ingredient] entities.
final class IngredientMapper {
  const IngredientMapper();

  Ingredient toDomain(IngredientsTableData row) {
    final dimension = Dimension.tryParse(row.dimension);
    if (dimension == null) {
      throw FormatException('Unknown dimension: ${row.dimension}');
    }
    return Ingredient(
      id: row.id,
      workspaceId: row.workspaceId,
      name: row.name,
      category: row.category,
      dimension: dimension,
      yieldRate: Percentage.fromFraction(Decimal.parse(row.yieldFraction)),
      defaultUnitCost:
          row.defaultUnitCostAmount == null ||
              row.defaultUnitCostCurrency == null
          ? null
          : Money(
              Decimal.parse(
                row.defaultUnitCostAmount!, // Checked non-null above.
              ),
              row.defaultUnitCostCurrency!, // Checked non-null above.
            ),
      densityGPerMl: row.densityGPerMl == null
          ? null
          : Decimal.parse(row.densityGPerMl!), // Checked non-null above.
      gramsPerPiece: row.gramsPerPiece == null
          ? null
          : Decimal.parse(row.gramsPerPiece!), // Checked non-null above.
      createdAt: DateTime.parse(row.createdAt).toUtc(),
      updatedAt: DateTime.parse(row.updatedAt).toUtc(),
      deletedAt: row.deletedAt == null
          ? null
          : DateTime.parse(row.deletedAt!).toUtc(), // Checked non-null above.
    );
  }

  IngredientsTableCompanion toCompanion(Ingredient ingredient) =>
      IngredientsTableCompanion(
        id: Value(ingredient.id),
        workspaceId: Value(ingredient.workspaceId),
        name: Value(ingredient.name),
        category: Value(ingredient.category),
        dimension: Value(ingredient.dimension.name),
        yieldFraction: Value(ingredient.yieldRate.fraction.toString()),
        defaultUnitCostAmount: Value(
          ingredient.defaultUnitCost?.amount.toString(),
        ),
        defaultUnitCostCurrency: Value(ingredient.defaultUnitCost?.currency),
        densityGPerMl: Value(ingredient.densityGPerMl?.toString()),
        gramsPerPiece: Value(ingredient.gramsPerPiece?.toString()),
        createdAt: Value(ingredient.createdAt.toUtc().toIso8601String()),
        updatedAt: Value(ingredient.updatedAt.toUtc().toIso8601String()),
        deletedAt: Value(ingredient.deletedAt?.toUtc().toIso8601String()),
      );
}
