import 'dart:convert';
import 'dart:io';

import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/updates/release_feed_exception.dart';

/// Reads the latest published GitHub Release for a repository using the Dart
/// SDK's [HttpClient] (no third-party HTTP plugins required).
///
/// Defaults to `https://github.com/<repo>/releases/latest` with
/// `followRedirects = false`, reading the `302 Location` tag redirect so
/// update checks never consume GitHub's 60 req/hr unauthenticated REST API
/// quota on shared Wi-Fi or mobile CGNAT networks. Also parses JSON payloads
/// when pointed at the GitHub REST API or a custom JSON endpoint.
final class GithubReleaseFeedReader implements ReleaseFeedReader {
  /// Creates a reader targeting [repository] (e.g. `Kevixx/Scandaglio`), or an
  /// explicit [endpointUri] for tests or API mirrors.
  GithubReleaseFeedReader({
    this.repository = defaultRepository,
    Uri? endpointUri,
    this.userAgent = 'Scandaglio',
    this.timeout = const Duration(seconds: 8),
    HttpClient Function()? httpClientFactory,
  }) : endpointUri =
           endpointUri ??
           Uri.https('github.com', '/$repository/releases/latest'),
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  /// Default GitHub repository slug (`owner/name`).
  static const String defaultRepository = 'Kevixx/Scandaglio';

  /// Repository slug (`owner/name`).
  final String repository;

  /// Endpoint queried for the latest release redirect or JSON payload.
  final Uri endpointUri;

  /// `User-Agent` header sent to GitHub.
  final String userAgent;

  /// Network connection and read timeout.
  final Duration timeout;

  final HttpClient Function() _httpClientFactory;

  @override
  Future<ReleaseInfo?> fetchLatestRelease() async {
    final client = _httpClientFactory()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(endpointUri).timeout(timeout)
        ..followRedirects = false;
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      request.headers.set('X-GitHub-Api-Version', '2022-11-28');

      final response = await request.close().timeout(timeout);
      if (_isRedirectStatus(response.statusCode)) {
        final location = response.headers.value(HttpHeaders.locationHeader);
        await response.drain<void>().timeout(timeout);
        return _parseRedirectLocation(location);
      }

      final body = await utf8.decodeStream(response).timeout(timeout);

      if (response.statusCode == HttpStatus.notFound) {
        return null;
      }
      if (response.statusCode != HttpStatus.ok) {
        throw ReleaseFeedException(
          'GitHub Releases returned HTTP ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      return _parsePayload(body);
    } on ReleaseFeedException {
      rethrow;
    } on Object catch (error) {
      throw ReleaseFeedException('Failed to fetch latest release: $error');
    } finally {
      client.close(force: true);
    }
  }

  static bool _isRedirectStatus(int statusCode) =>
      statusCode == HttpStatus.movedPermanently ||
      statusCode == HttpStatus.found ||
      statusCode == HttpStatus.seeOther ||
      statusCode == HttpStatus.temporaryRedirect ||
      statusCode == HttpStatus.permanentRedirect;

  ReleaseInfo? _parseRedirectLocation(String? location) {
    if (location == null || location.trim().isEmpty) return null;
    final target = endpointUri.resolve(location.trim());
    final segments = target.pathSegments;
    final tagIndex = segments.indexOf('tag');
    if (tagIndex < 1 ||
        segments[tagIndex - 1] != 'releases' ||
        tagIndex + 1 >= segments.length) {
      return null;
    }
    final rawTag = Uri.decodeComponent(segments[tagIndex + 1]).trim();
    if (rawTag.isEmpty) return null;
    final version = SemanticVersion.tryParse(rawTag);
    if (version == null) return null;
    final htmlUrl = target.scheme == 'https' && target.host == 'github.com'
        ? target
        : Uri.https('github.com', '/$repository/releases/tag/$rawTag');
    return ReleaseInfo(
      tagName: rawTag,
      version: version,
      htmlUrl: htmlUrl,
    );
  }

  ReleaseInfo? _parsePayload(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (error) {
      throw ReleaseFeedException('Invalid JSON from GitHub Releases: $error');
    }
    if (decoded is! Map<String, Object?>) {
      throw const ReleaseFeedException(
        'Unexpected JSON shape from GitHub Releases.',
      );
    }

    if (decoded['draft'] == true || decoded['prerelease'] == true) {
      return null;
    }

    final tagName = decoded['tag_name'];
    if (tagName is! String || tagName.trim().isEmpty) {
      return null;
    }
    final version = SemanticVersion.tryParse(tagName);
    if (version == null) {
      return null;
    }

    final rawHtmlUrl = decoded['html_url'];
    final htmlUrl = rawHtmlUrl is String && rawHtmlUrl.isNotEmpty
        ? Uri.tryParse(rawHtmlUrl)
        : null;
    final resolvedUrl =
        htmlUrl ??
        Uri.https('github.com', '/$repository/releases/tag/$tagName');

    final rawPublishedAt = decoded['published_at'];
    final publishedAt = rawPublishedAt is String
        ? DateTime.tryParse(rawPublishedAt)?.toUtc()
        : null;

    final rawNotes = decoded['body'];
    final notes = rawNotes is String && rawNotes.trim().isNotEmpty
        ? rawNotes.trim()
        : null;

    final assets = <ReleaseAsset>[];
    final rawAssets = decoded['assets'];
    if (rawAssets is List<Object?>) {
      for (final entry in rawAssets) {
        if (entry is! Map<String, Object?>) continue;
        final name = entry['name'];
        final rawUrl = entry['browser_download_url'];
        if (name is! String ||
            name.trim().isEmpty ||
            rawUrl is! String ||
            rawUrl.isEmpty) {
          continue;
        }
        final url = Uri.tryParse(rawUrl);
        if (url == null) continue;
        final rawSize = entry['size'];
        assets.add(
          ReleaseAsset(
            name: name.trim(),
            downloadUrl: url,
            sizeBytes: rawSize is int && rawSize > 0 ? rawSize : null,
          ),
        );
      }
    }

    return ReleaseInfo(
      tagName: tagName.trim(),
      version: version,
      htmlUrl: resolvedUrl,
      publishedAt: publishedAt,
      releaseNotes: notes,
      assets: assets,
    );
  }
}
