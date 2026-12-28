import 'dart:convert';
import 'dart:io';

import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/src/updates/release_feed_exception.dart';

/// Reads the latest published GitHub Release for a repository using the Dart
/// SDK's [HttpClient] (no third-party HTTP plugins required).
final class GithubReleaseFeedReader implements ReleaseFeedReader {
  /// Creates a reader targeting [repository] (e.g. `Kevixx/Scandaglio`), or an
  /// explicit [endpointUri] for tests.
  GithubReleaseFeedReader({
    this.repository = defaultRepository,
    Uri? endpointUri,
    this.userAgent = 'Scandaglio',
    this.timeout = const Duration(seconds: 8),
    HttpClient Function()? httpClientFactory,
  }) : endpointUri =
           endpointUri ??
           Uri.https(
             'api.github.com',
             '/repos/$repository/releases/latest',
           ),
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  /// Default GitHub repository slug (`owner/name`).
  static const String defaultRepository = 'Kevixx/Scandaglio';

  /// Repository slug (`owner/name`).
  final String repository;

  /// Endpoint queried for the latest release JSON payload.
  final Uri endpointUri;

  /// `User-Agent` header required by the GitHub REST API.
  final String userAgent;

  /// Network connection and read timeout.
  final Duration timeout;

  final HttpClient Function() _httpClientFactory;

  @override
  Future<ReleaseInfo?> fetchLatestRelease() async {
    final client = _httpClientFactory()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(endpointUri).timeout(timeout);
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      request.headers.set('X-GitHub-Api-Version', '2022-11-28');

      final response = await request.close().timeout(timeout);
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
