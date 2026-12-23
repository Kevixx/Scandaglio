import 'package:scandaglio_core/src/shared/id_generator.dart';

/// Deterministic [IdGenerator] producing predictable ids (`prefix-1`, …).
final class SequentialIdGenerator implements IdGenerator {
  /// Creates a generator with an optional [prefix].
  SequentialIdGenerator({this.prefix = 'id'});

  /// Prefix prepended to each counter value.
  final String prefix;

  int _counter = 0;

  @override
  String newId() {
    _counter += 1;
    return '$prefix-$_counter';
  }
}
