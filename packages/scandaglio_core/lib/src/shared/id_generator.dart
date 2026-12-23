/// Generates unique, sync-safe entity ids (UUID v7 in production).
abstract interface class IdGenerator {
  /// A new unique id.
  String newId();
}
