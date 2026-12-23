import 'package:scandaglio_core/src/shared/clock.dart';

/// [Clock] backed by the system time.
final class SystemClock implements Clock {
  /// Creates a system clock.
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}
