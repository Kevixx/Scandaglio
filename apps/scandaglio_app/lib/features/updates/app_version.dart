import 'package:scandaglio_core/scandaglio_core.dart';

/// Build-time application version injected via `--dart-define=APP_VERSION=...`.
///
/// Falls back to the current pubspec version when built without an explicit
/// define (e.g. plain `flutter run` or widget tests).
final class AppVersion {
  const AppVersion._();

  /// Fallback version kept in sync with `pubspec.yaml`.
  static const String fallback = '0.2.2';

  /// Raw version string embedded at compile time.
  static const String raw = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: fallback,
  );

  /// Parsed [SemanticVersion] of the running application.
  static SemanticVersion get current =>
      SemanticVersion.tryParse(raw) ?? SemanticVersion(0, 2, 2);
}
