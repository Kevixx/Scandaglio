import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/ingredients/ingredient.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_repository.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_validator.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/dimension.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/id_generator.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';

/// Creates or updates an ingredient (US-101, US-102, US-104).
final class SaveIngredient {
  /// Creates the use case.
  const SaveIngredient({
    required IngredientRepository repository,
    required Clock clock,
    required IdGenerator ids,
    IngredientValidator validator = const IngredientValidator(),
  }) : _repository = repository,
       _clock = clock,
       _ids = ids,
       _validator = validator;

  final IngredientRepository _repository;
  final Clock _clock;
  final IdGenerator _ids;
  final IngredientValidator _validator;

  /// Saves the ingredient; pass [id] to update an existing one.
  Future<Result<Ingredient>> call({
    required String workspaceId,
    required String name,
    required Dimension dimension,
    required Percentage yieldRate,
    String category = '',
    Money? defaultUnitCost,
    String? currency,
    Decimal? densityGPerMl,
    Decimal? gramsPerPiece,
    String? id,
  }) async {
    final codes = _validator.validate(
      name: name,
      dimension: dimension,
      yieldRate: yieldRate,
      defaultUnitCost: defaultUnitCost,
      currency: currency,
      densityGPerMl: densityGPerMl,
      gramsPerPiece: gramsPerPiece,
    );
    if (codes.isNotEmpty) return Err(ValidationFailure(codes));

    final now = _clock.nowUtc();
    var createdAt = now;
    if (id != null) {
      final existing = await _repository.findById(id);
      if (existing == null) return Err(NotFoundFailure(id));
      createdAt = existing.createdAt;
    }
    final ingredient = Ingredient(
      id: id ?? _ids.newId(),
      workspaceId: workspaceId,
      name: name.trim(),
      category: category.trim(),
      dimension: dimension,
      yieldRate: yieldRate,
      defaultUnitCost: defaultUnitCost,
      densityGPerMl: densityGPerMl,
      gramsPerPiece: gramsPerPiece,
      createdAt: createdAt,
      updatedAt: now,
    );
    await _repository.save(ingredient);
    return Ok(ingredient);
  }
}
