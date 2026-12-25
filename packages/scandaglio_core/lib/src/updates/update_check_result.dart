import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/updates/release_info.dart';
import 'package:scandaglio_core/src/updates/semantic_version.dart';

/// Outcome of comparing the running app version against the latest release.
@immutable
sealed class UpdateCheckResult {
  const UpdateCheckResult({required this.currentVersion});

  /// Running version of the application.
  final SemanticVersion currentVersion;
}

/// The installed build is up to date with (or newer than) the latest release.
final class UpToDate extends UpdateCheckResult {
  /// Creates an [UpToDate] result.
  const UpToDate({
    required super.currentVersion,
    required this.latestVersion,
  });

  /// Latest published version reported by the release feed.
  final SemanticVersion latestVersion;

  @override
  bool operator ==(Object other) =>
      other is UpToDate &&
      other.currentVersion == currentVersion &&
      other.latestVersion == latestVersion;

  @override
  int get hashCode => Object.hash(currentVersion, latestVersion);
}

/// A newer version is published and available to install.
final class UpdateAvailable extends UpdateCheckResult {
  /// Creates an [UpdateAvailable] result.
  const UpdateAvailable({
    required super.currentVersion,
    required this.latestRelease,
  });

  /// Published release that supersedes [currentVersion].
  final ReleaseInfo latestRelease;

  @override
  bool operator ==(Object other) =>
      other is UpdateAvailable &&
      other.currentVersion == currentVersion &&
      other.latestRelease == latestRelease;

  @override
  int get hashCode => Object.hash(currentVersion, latestRelease);
}
