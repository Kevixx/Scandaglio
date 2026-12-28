import 'package:meta/meta.dart';

/// A downloadable file attached to a published release (e.g. `.dmg`, `.zip`).
@immutable
final class ReleaseAsset {
  /// Creates a [ReleaseAsset] record.
  const ReleaseAsset({
    required this.name,
    required this.downloadUrl,
    this.sizeBytes,
  });

  /// File name published on the release (e.g. `Scandaglio-macOS.dmg`).
  final String name;

  /// Direct HTTPS download URL for this asset.
  final Uri downloadUrl;

  /// Optional file size in bytes when provided by the release feed.
  final int? sizeBytes;

  @override
  bool operator ==(Object other) =>
      other is ReleaseAsset &&
      other.name == name &&
      other.downloadUrl == downloadUrl &&
      other.sizeBytes == sizeBytes;

  @override
  int get hashCode => Object.hash(name, downloadUrl, sizeBytes);
}
