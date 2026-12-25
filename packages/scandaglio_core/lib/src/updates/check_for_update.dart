import 'package:scandaglio_core/src/updates/release_feed_reader.dart';
import 'package:scandaglio_core/src/updates/semantic_version.dart';
import 'package:scandaglio_core/src/updates/update_check_result.dart';

/// Compares the running application version against the latest published
/// release from [ReleaseFeedReader] (US-906).
final class CheckForUpdate {
  /// Creates a [CheckForUpdate] use case backed by [feed].
  const CheckForUpdate({required ReleaseFeedReader feed}) : _feed = feed;

  final ReleaseFeedReader _feed;

  /// Checks whether a newer release exists than [currentVersion].
  ///
  /// Returns `null` when the release feed has no published stable release.
  Future<UpdateCheckResult?> call({
    required SemanticVersion currentVersion,
  }) async {
    final latest = await _feed.fetchLatestRelease();
    if (latest == null) return null;

    if (latest.version.isNewerThan(currentVersion)) {
      return UpdateAvailable(
        currentVersion: currentVersion,
        latestRelease: latest,
      );
    }

    return UpToDate(
      currentVersion: currentVersion,
      latestVersion: latest.version,
    );
  }
}
