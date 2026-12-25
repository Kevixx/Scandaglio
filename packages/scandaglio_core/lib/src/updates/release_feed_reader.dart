import 'package:scandaglio_core/src/updates/release_info.dart';

/// Focused port for reading the latest published release from an upstream feed.
abstract interface class ReleaseFeedReader {
  /// Fetches the latest stable release, or returns `null` if none exists.
  Future<ReleaseInfo?> fetchLatestRelease();
}
