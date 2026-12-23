import 'package:scandaglio_core/src/shared/failure.dart';

/// Outcome of an operation that can fail in an expected way.
///
/// Sealed hierarchies live in a single file by necessity.
sealed class Result<T> {
  const Result();

  /// The value on success, otherwise `null`.
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };

  /// The failure on error, otherwise `null`.
  Failure? get failureOrNull => switch (this) {
    Ok<T>() => null,
    Err<T>(:final failure) => failure,
  };

  /// Whether this is an [Ok].
  bool get isOk => this is Ok<T>;
}

/// Successful [Result] carrying [value].
final class Ok<T> extends Result<T> {
  /// Wraps [value].
  const Ok(this.value);

  /// The successful value.
  final T value;
}

/// Failed [Result] carrying [failure].
final class Err<T> extends Result<T> {
  /// Wraps [failure].
  const Err(this.failure);

  /// Why the operation failed.
  final Failure failure;
}
