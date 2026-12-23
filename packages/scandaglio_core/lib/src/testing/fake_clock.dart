import 'package:scandaglio_core/src/shared/clock.dart';

/// Deterministic [Clock] for tests.
final class FakeClock implements Clock {
  /// Creates a clock starting at [initial] (converted to UTC).
  FakeClock(DateTime initial) : _now = initial.toUtc();

  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  /// Advances the clock by [duration].
  void advance(Duration duration) {
    _now = _now.add(duration);
  }

  /// Sets the clock to [instant] (converted to UTC).
  void set(DateTime instant) {
    _now = instant.toUtc();
  }
}
