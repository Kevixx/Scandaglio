import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:uuid/uuid.dart';

/// Generates time-ordered UUID v7 ids suitable for offline-first sync.
final class UuidV7Generator implements IdGenerator {
  /// Creates a UUID v7 generator.
  const UuidV7Generator({Uuid uuid = const Uuid()}) : _uuid = uuid;

  final Uuid _uuid;

  @override
  String newId() => _uuid.v7();
}
