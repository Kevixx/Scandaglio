import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/updates/release_asset.dart';
import 'package:scandaglio_core/src/updates/semantic_version.dart';

/// Metadata describing a published Scandaglio release (e.g. from GitHub).
@immutable
final class ReleaseInfo {
  /// Creates a [ReleaseInfo] record.
  ReleaseInfo({
    required this.tagName,
    required this.version,
    required this.htmlUrl,
    this.publishedAt,
    this.releaseNotes,
    List<ReleaseAsset> assets = const [],
  }) : assets = List<ReleaseAsset>.unmodifiable(assets);

  /// Original release tag (e.g. `v0.3.0`).
  final String tagName;

  /// Parsed semantic version of this release.
  final SemanticVersion version;

  /// Web URL of the release page.
  final Uri htmlUrl;

  /// UTC timestamp when the release was published, if known.
  final DateTime? publishedAt;

  /// Optional plain-text or Markdown release notes.
  final String? releaseNotes;

  /// Downloadable release assets (e.g. `Scandaglio-macOS.dmg`).
  final List<ReleaseAsset> assets;

  /// Returns the first asset matching [name] (case-insensitive), or `null`.
  ReleaseAsset? assetNamed(String name) {
    final lower = name.toLowerCase();
    for (final asset in assets) {
      if (asset.name.toLowerCase() == lower) return asset;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is ReleaseInfo &&
      other.tagName == tagName &&
      other.version == version &&
      other.htmlUrl == htmlUrl &&
      other.publishedAt == publishedAt &&
      other.releaseNotes == releaseNotes &&
      _listEquals(other.assets, assets);

  @override
  int get hashCode => Object.hash(
    tagName,
    version,
    htmlUrl,
    publishedAt,
    releaseNotes,
    Object.hashAll(assets),
  );

  static bool _listEquals(List<ReleaseAsset> a, List<ReleaseAsset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
