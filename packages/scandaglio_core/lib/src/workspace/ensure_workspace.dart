import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/shared/clock.dart';
import 'package:scandaglio_core/src/shared/id_generator.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/workspace/costing_method.dart';
import 'package:scandaglio_core/src/workspace/workspace.dart';
import 'package:scandaglio_core/src/workspace/workspace_repository.dart';

/// Returns the local workspace, creating one with sensible Italian
/// restaurant defaults on first launch (EUR, VAT 10 %, target food cost
/// 30 %, Q-factor 3 %, last price).
final class EnsureWorkspace {
  /// Creates the use case.
  const EnsureWorkspace({
    required WorkspaceRepository repository,
    required Clock clock,
    required IdGenerator ids,
  }) : _repository = repository,
       _clock = clock,
       _ids = ids;

  final WorkspaceRepository _repository;
  final Clock _clock;
  final IdGenerator _ids;

  /// The existing or newly created workspace. [defaultName] is
  /// supplied by the UI (localized).
  Future<Workspace> call({required String defaultName}) async {
    final existing = await _repository.findFirst();
    if (existing != null) return existing;
    final now = _clock.nowUtc();
    final workspace = Workspace(
      id: _ids.newId(),
      name: defaultName,
      currency: 'EUR',
      vatRate: Percentage.fromPercent(Decimal.fromInt(10)),
      targetFoodCost: Percentage.fromPercent(Decimal.fromInt(30)),
      defaultQFactor: Percentage.fromPercent(Decimal.fromInt(3)),
      costingMethod: CostingMethod.lastPrice,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.save(workspace);
    return workspace;
  }
}
