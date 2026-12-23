import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';
import 'package:scandaglio_core/src/workspace/costing_method.dart';
import 'package:scandaglio_core/src/workspace/workspace.dart';
import 'package:scandaglio_core/src/workspace/workspace_repository.dart';

/// Updates workspace settings (US-703).
final class SaveWorkspaceSettings {
  /// Creates the use case.
  const SaveWorkspaceSettings({
    required WorkspaceRepository repository,
    required Clock clock,
  }) : _repository = repository,
       _clock = clock;

  final WorkspaceRepository _repository;
  final Clock _clock;

  static final RegExp _currencyPattern = RegExp(r'^[A-Z]{3}$');

  /// Validates and saves the settings of workspace [id].
  Future<Result<Workspace>> call({
    required String id,
    required String name,
    required String currency,
    required Percentage vatRate,
    required Percentage targetFoodCost,
    required Percentage defaultQFactor,
    required CostingMethod costingMethod,
  }) async {
    final normalizedCurrency = currency.trim().toUpperCase();
    final codes = <ValidationCode>{
      if (name.trim().isEmpty) ValidationCode.nameRequired,
      if (!_currencyPattern.hasMatch(normalizedCurrency))
        ValidationCode.currencyInvalid,
      if (vatRate.isNegative || vatRate > Percentage.hundred)
        ValidationCode.percentageOutOfRange,
      if (!targetFoodCost.isPositive || targetFoodCost >= Percentage.hundred)
        ValidationCode.percentageOutOfRange,
      if (defaultQFactor.isNegative || defaultQFactor > Percentage.hundred)
        ValidationCode.percentageOutOfRange,
    };
    if (codes.isNotEmpty) return Err(ValidationFailure(codes.toList()));

    final existing = await _repository.findById(id);
    if (existing == null) return Err(NotFoundFailure(id));
    final updated = existing.copyWith(
      name: name.trim(),
      currency: normalizedCurrency,
      vatRate: vatRate,
      targetFoodCost: targetFoodCost,
      defaultQFactor: defaultQFactor,
      costingMethod: costingMethod,
      updatedAt: _clock.nowUtc(),
    );
    await _repository.save(updated);
    return Ok(updated);
  }
}
