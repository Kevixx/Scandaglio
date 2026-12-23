import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/database/scandaglio_database.dart';

/// Maps between recipe Drift rows and [Recipe] domain entities.
final class RecipeMapper {
  const RecipeMapper();

  Recipe toDomain(
    RecipesTableData header,
    List<RecipeLinesTableData> lineRows,
  ) => Recipe(
    id: header.id,
    workspaceId: header.workspaceId,
    name: header.name,
    portions: Decimal.parse(header.portions),
    lines: [for (final row in lineRows) _lineToDomain(row)],
    qFactor: header.qFactorFraction == null
        ? null
        : Percentage.fromFraction(
            Decimal.parse(header.qFactorFraction!), // Checked non-null above.
          ),
    targetFoodCost: header.targetFoodCostFraction == null
        ? null
        : Percentage.fromFraction(
            Decimal.parse(
              header.targetFoodCostFraction!, // Checked non-null above.
            ),
          ),
    menuPrice:
        header.menuPriceAmount == null || header.menuPriceCurrency == null
        ? null
        : Money(
            Decimal.parse(header.menuPriceAmount!), // Checked non-null above.
            header.menuPriceCurrency!, // Checked non-null above.
          ),
    notes: header.notes,
    createdAt: DateTime.parse(header.createdAt).toUtc(),
    updatedAt: DateTime.parse(header.updatedAt).toUtc(),
    deletedAt: header.deletedAt == null
        ? null
        : DateTime.parse(header.deletedAt!).toUtc(), // Checked non-null above.
  );

  RecipesTableCompanion toHeaderCompanion(Recipe recipe) =>
      RecipesTableCompanion(
        id: Value(recipe.id),
        workspaceId: Value(recipe.workspaceId),
        name: Value(recipe.name),
        portions: Value(recipe.portions.toString()),
        qFactorFraction: Value(recipe.qFactor?.fraction.toString()),
        targetFoodCostFraction: Value(
          recipe.targetFoodCost?.fraction.toString(),
        ),
        menuPriceAmount: Value(recipe.menuPrice?.amount.toString()),
        menuPriceCurrency: Value(recipe.menuPrice?.currency),
        notes: Value(recipe.notes),
        createdAt: Value(recipe.createdAt.toUtc().toIso8601String()),
        updatedAt: Value(recipe.updatedAt.toUtc().toIso8601String()),
        deletedAt: Value(recipe.deletedAt?.toUtc().toIso8601String()),
      );

  List<RecipeLinesTableCompanion> toLineCompanions(Recipe recipe) {
    final createdIso = recipe.createdAt.toUtc().toIso8601String();
    final updatedIso = recipe.updatedAt.toUtc().toIso8601String();
    return [
      for (var i = 0; i < recipe.lines.length; i++)
        RecipeLinesTableCompanion(
          id: Value(recipe.lines[i].id),
          workspaceId: Value(recipe.workspaceId),
          recipeId: Value(recipe.id),
          ingredientId: Value(recipe.lines[i].ingredientId),
          position: Value(i),
          quantityAmount: Value(recipe.lines[i].quantity.amount.toString()),
          quantityUnit: Value(recipe.lines[i].quantity.unit.code),
          createdAt: Value(createdIso),
          updatedAt: Value(updatedIso),
          deletedAt: const Value(null),
        ),
    ];
  }

  RecipeLine _lineToDomain(RecipeLinesTableData row) {
    final unit = Unit.tryParse(row.quantityUnit);
    if (unit == null) {
      throw FormatException('Unknown unit code: ${row.quantityUnit}');
    }
    return RecipeLine(
      id: row.id,
      ingredientId: row.ingredientId,
      quantity: Quantity(Decimal.parse(row.quantityAmount), unit),
    );
  }
}
