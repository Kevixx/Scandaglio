import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/daos/purchase_dao.dart';
import 'package:scandaglio_data/src/mappers/purchase_mapper.dart';

/// Drift-backed implementation of [PurchaseRepository].
final class DriftPurchaseRepository implements PurchaseRepository {
  const DriftPurchaseRepository(
    this._dao, {
    PurchaseMapper mapper = const PurchaseMapper(),
  }) : _mapper = mapper;

  final PurchaseDao _dao;
  final PurchaseMapper _mapper;

  @override
  Stream<List<Purchase>> watchAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) => _dao
      .watchAll(workspaceId, includeDeleted: includeDeleted)
      .map(
        (items) => List.unmodifiable([
          for (final (header, lines) in items) _mapper.toDomain(header, lines),
        ]),
      );

  @override
  Future<List<Purchase>> findAll(
    String workspaceId, {
    bool includeDeleted = false,
  }) async {
    final items = await _dao.findAll(
      workspaceId,
      includeDeleted: includeDeleted,
    );
    return List.unmodifiable([
      for (final (header, lines) in items) _mapper.toDomain(header, lines),
    ]);
  }

  @override
  Future<Purchase?> findById(String id) async {
    final record = await _dao.findById(id);
    if (record == null) return null;
    return _mapper.toDomain(record.$1, record.$2);
  }

  @override
  Future<void> save(Purchase purchase) => _dao.upsertWithLines(
    purchase: _mapper.toHeaderCompanion(purchase),
    lines: _mapper.toLineCompanions(purchase),
    purchaseId: purchase.id,
    updatedAtIso: purchase.updatedAt.toUtc().toIso8601String(),
  );
}
