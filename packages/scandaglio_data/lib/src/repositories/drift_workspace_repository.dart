import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/daos/workspace_dao.dart';
import 'package:scandaglio_data/src/mappers/workspace_mapper.dart';

/// Drift-backed implementation of [WorkspaceRepository].
final class DriftWorkspaceRepository implements WorkspaceRepository {
  const DriftWorkspaceRepository(
    this._dao, {
    WorkspaceMapper mapper = const WorkspaceMapper(),
  }) : _mapper = mapper;

  final WorkspaceDao _dao;
  final WorkspaceMapper _mapper;

  @override
  Stream<Workspace?> watch(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : _mapper.toDomain(row));

  @override
  Future<Workspace?> findById(String id) async {
    final row = await _dao.findById(id);
    return row == null ? null : _mapper.toDomain(row);
  }

  @override
  Future<Workspace?> findFirst() async {
    final row = await _dao.findFirst();
    return row == null ? null : _mapper.toDomain(row);
  }

  @override
  Future<void> save(Workspace workspace) =>
      _dao.upsert(_mapper.toCompanion(workspace));
}
