import 'package:meta/meta.dart';

/// Parsed Semantic Versioning 2.0.0 identifier (e.g. `0.2.2`, `v1.0.0-rc.1`).
///
/// Build metadata (`+12`) is accepted when parsing and ignored when comparing
/// precedence, per SemVer 2.0.0 §10.
@immutable
final class SemanticVersion implements Comparable<SemanticVersion> {
  /// Creates a [SemanticVersion] with non-negative numeric components.
  SemanticVersion(
    this.major,
    this.minor,
    this.patch, {
    List<String> prerelease = const [],
  }) : prerelease = List.unmodifiable(prerelease) {
    if (major < 0 || minor < 0 || patch < 0) {
      throw ArgumentError('Version numbers must be non-negative.');
    }
  }

  /// Major version number.
  final int major;

  /// Minor version number.
  final int minor;

  /// Patch version number.
  final int patch;

  /// Optional dot-separated prerelease identifiers (empty for stable releases).
  final List<String> prerelease;

  /// Whether this version carries prerelease identifiers (e.g. `-beta.1`).
  bool get isPrerelease => prerelease.isNotEmpty;

  static final RegExp _pattern = RegExp(
    r'^[vV]?(\d+)\.(\d+)(?:\.(\d+))?(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?(?:\+[0-9A-Za-z.-]+)?$',
  );

  /// Parses [raw] into a [SemanticVersion], or returns `null` if invalid.
  static SemanticVersion? tryParse(String raw) {
    final trimmed = raw.trim();
    final match = _pattern.firstMatch(trimmed);
    if (match == null) return null;

    final major = int.tryParse(match.group(1)!); // Regex guarantees digits.
    final minor = int.tryParse(match.group(2)!); // Regex guarantees digits.
    final patchGroup = match.group(3);
    final patch = patchGroup == null ? 0 : int.tryParse(patchGroup);
    if (major == null || minor == null || patch == null) return null;

    final preGroup = match.group(4);
    final prerelease = preGroup == null || preGroup.isEmpty
        ? const <String>[]
        : preGroup.split('.');

    return SemanticVersion(major, minor, patch, prerelease: prerelease);
  }

  /// Whether `this` represents a newer release than [other].
  bool isNewerThan(SemanticVersion other) => compareTo(other) > 0;

  @override
  int compareTo(SemanticVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);

    // Stable release has higher precedence than a prerelease of the same core.
    if (prerelease.isEmpty && other.prerelease.isEmpty) return 0;
    if (prerelease.isEmpty) return 1;
    if (other.prerelease.isEmpty) return -1;

    final shared = prerelease.length < other.prerelease.length
        ? prerelease.length
        : other.prerelease.length;
    for (var i = 0; i < shared; i++) {
      final a = prerelease[i];
      final b = other.prerelease[i];
      if (a == b) continue;

      final aNum = int.tryParse(a);
      final bNum = int.tryParse(b);
      if (aNum != null && bNum != null) return aNum.compareTo(bNum);
      // Numeric identifiers always have lower precedence than non-numeric ones.
      if (aNum != null) return -1;
      if (bNum != null) return 1;
      return a.compareTo(b);
    }

    return prerelease.length.compareTo(other.prerelease.length);
  }

  /// Canonical version string without leading `v` (e.g. `0.2.2`).
  @override
  String toString() {
    final core = '$major.$minor.$patch';
    if (prerelease.isEmpty) return core;
    return '$core-${prerelease.join('.')}';
  }

  /// Tag form prefixed with `v` (e.g. `v0.2.2`).
  String toTag() => 'v$this';

  @override
  bool operator ==(Object other) =>
      other is SemanticVersion && compareTo(other) == 0;

  @override
  int get hashCode =>
      Object.hash(major, minor, patch, Object.hashAll(prerelease));
}
