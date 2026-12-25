import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/updates/semantic_version.dart';

/// Metadata describing a published Scandaglio release (e.g. from GitHub).
@immutable
final class ReleaseInfo {
  /// Creates a [ReleaseInfo] record.
  const ReleaseInfo({
    required this.tagName,
    required this.version,
    required this.htmlUrl,
    this.publishedAt,
    this.releaseNotes,
  });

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

  @override
  bool operator ==(Object other) =>
      other is ReleaseInfo &&
      other.tagName == tagName &&
      other.version == version &&
      other.htmlUrl == htmlUrl &&
      other.publishedAt == publishedAt &&
      other.releaseNotes == releaseNotes;

  @override
  int get hashCode =>
      Object.hash(tagName, version, htmlUrl, publishedAt, releaseNotes);
}
