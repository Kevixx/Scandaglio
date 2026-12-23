import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/daos/ingredient_dao.dart';
import 'package:scandaglio_data/src/mappers/ingredient_mapper.dart';

/// Drift-backed implementation of [IngredientRepository].
final class DriftIngredientRepository implements IngredientRepository {
  const DriftIngredientRepository(
    this._dao, {
    IngredientMapper mapper = const IngredientMapper(),
  }) : _mapper = mapper;

  final IngredientDao _dao;
  final IngredientMapper _mapper;

  @override
  Stream<List<Ingredient>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) => _dao
      .watchAll(workspaceId, includeDeleted: includeDeleted)
      .map((rows) => List.unmodifiable(rows.map(_mapper.toDomain)));

  @override
  Future<Ingredient?> findById(String id) async {
    final row = await _dao.findById(id);
    return row == null ? null : _mapper.toDomain(row);
  }

  @override
  Future<void> save(Ingredient ingredient) =>
      _dao.upsert(_mapper.toCompanion(ingredient));
}
