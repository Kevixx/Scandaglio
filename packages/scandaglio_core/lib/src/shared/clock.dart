/// Source of the current time. Inject it so tests are deterministic.
abstract interface class Clock {
  /// The current instant, in UTC.
  DateTime nowUtc();
}
