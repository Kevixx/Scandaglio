import 'dart:convert';
import 'dart:io';

import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';
import 'package:test/test.dart';

Future<void> _respond(
  HttpRequest request,
  int statusCode,
  String body, {
  ContentType? contentType,
}) async {
  request.response.statusCode = statusCode;
  if (contentType != null) {
    request.response.headers.contentType = contentType;
  }
  request.response.write(body);
  await request.response.close();
}

void main() {
  group('GithubReleaseFeedReader', () {
    late HttpServer server;
    late Future<void> Function(HttpRequest request) handler;

    setUp(() async {
      handler = (request) => _respond(request, HttpStatus.notFound, '');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
        ..listen((request) async => handler(request));
    });

    tearDown(() async {
      await server.close(force: true);
    });

    Uri endpoint() => Uri.http(
      '${server.address.address}:${server.port}',
      '/repos/Kevixx/Scandaglio/releases/latest',
    );

    test(
      'parses valid latest GitHub release and sends required headers',
      () async {
        String? capturedAccept;
        String? capturedUserAgent;
        handler = (request) async {
          capturedAccept = request.headers.value(HttpHeaders.acceptHeader);
          capturedUserAgent = request.headers.value(
            HttpHeaders.userAgentHeader,
          );
          await _respond(
            request,
            HttpStatus.ok,
            jsonEncode({
              'tag_name': 'v0.3.0',
              'html_url':
                  'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.0',
              'published_at': '2026-12-25T00:00:00Z',
              'body': 'Discreet version check.',
              'draft': false,
              'prerelease': false,
              'assets': [
                {
                  'name': 'Scandaglio-macOS.dmg',
                  'browser_download_url':
                      'https://github.com/Kevixx/Scandaglio/releases/download/v0.3.0/Scandaglio-macOS.dmg',
                  'size': 25165824,
                },
                {'name': '', 'browser_download_url': 'https://example.com/bad'},
                'not-a-map',
              ],
            }),
            contentType: ContentType.json,
          );
        };

        final reader = GithubReleaseFeedReader(
          endpointUri: endpoint(),
          userAgent: 'Scandaglio/0.2.2',
        );
        final release = await reader.fetchLatestRelease();

        expect(capturedAccept, 'application/vnd.github+json');
        expect(capturedUserAgent, 'Scandaglio/0.2.2');
        expect(
          release,
          ReleaseInfo(
            tagName: 'v0.3.0',
            version: SemanticVersion(0, 3, 0),
            htmlUrl: Uri.parse(
              'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.0',
            ),
            publishedAt: DateTime.utc(2026, 12, 25),
            releaseNotes: 'Discreet version check.',
            assets: [
              ReleaseAsset(
                name: 'Scandaglio-macOS.dmg',
                downloadUrl: Uri.parse(
                  'https://github.com/Kevixx/Scandaglio/releases/download/v0.3.0/Scandaglio-macOS.dmg',
                ),
                sizeBytes: 25165824,
              ),
            ],
          ),
        );
      },
    );

    test('returns null on 404, draft, prerelease, or non-semver tag', () async {
      final reader = GithubReleaseFeedReader(endpointUri: endpoint());

      // 404 (no releases yet)
      expect(await reader.fetchLatestRelease(), isNull);

      // draft
      handler = (request) => _respond(
        request,
        HttpStatus.ok,
        jsonEncode({'tag_name': 'v0.4.0', 'draft': true}),
      );
      expect(await reader.fetchLatestRelease(), isNull);

      // prerelease
      handler = (request) => _respond(
        request,
        HttpStatus.ok,
        jsonEncode({'tag_name': 'v0.4.0-rc.1', 'prerelease': true}),
      );
      expect(await reader.fetchLatestRelease(), isNull);

      // missing / invalid tag
      handler = (request) => _respond(
        request,
        HttpStatus.ok,
        jsonEncode({'tag_name': 'nightly'}),
      );
      expect(await reader.fetchLatestRelease(), isNull);
    });

    test(
      'falls back to repository release tag URL when html_url is omitted',
      () async {
        handler = (request) => _respond(
          request,
          HttpStatus.ok,
          jsonEncode({'tag_name': 'v0.3.1'}),
        );

        final reader = GithubReleaseFeedReader(endpointUri: endpoint());
        final release = await reader.fetchLatestRelease();

        expect(release?.version, SemanticVersion(0, 3, 1));
        expect(
          release?.htmlUrl,
          Uri.https('github.com', '/Kevixx/Scandaglio/releases/tag/v0.3.1'),
        );
      },
    );

    test(
      'throws ReleaseFeedException on HTTP error, bad JSON, or network error',
      () async {
        final reader = GithubReleaseFeedReader(endpointUri: endpoint());

        // 403 rate-limited
        handler = (request) =>
            _respond(request, HttpStatus.forbidden, 'rate limited');
        await expectLater(
          reader.fetchLatestRelease(),
          throwsA(
            isA<ReleaseFeedException>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having((e) => e.toString(), 'toString', contains('403')),
          ),
        );

        // invalid JSON
        handler = (request) =>
            _respond(request, HttpStatus.ok, '{not valid json');
        await expectLater(
          reader.fetchLatestRelease(),
          throwsA(isA<ReleaseFeedException>()),
        );

        // unexpected JSON root type
        handler = (request) => _respond(request, HttpStatus.ok, '[]');
        await expectLater(
          reader.fetchLatestRelease(),
          throwsA(isA<ReleaseFeedException>()),
        );

        // unreachable port
        final deadReader = GithubReleaseFeedReader(
          endpointUri: Uri.http('127.0.0.1:1', '/latest'),
          timeout: const Duration(milliseconds: 500),
        );
        await expectLater(
          deadReader.fetchLatestRelease(),
          throwsA(
            isA<ReleaseFeedException>().having(
              (e) => e.toString(),
              'toString',
              contains('ReleaseFeedException:'),
            ),
          ),
        );
      },
    );

    test(
      'parses 302 redirect from github.com/releases/latest without API quota',
      () async {
        handler = (request) async {
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(
              HttpHeaders.locationHeader,
              'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.3',
            );
          await request.response.close();
        };

        final reader = GithubReleaseFeedReader(endpointUri: endpoint());
        final release = await reader.fetchLatestRelease();

        expect(
          release,
          ReleaseInfo(
            tagName: 'v0.3.3',
            version: SemanticVersion(0, 3, 3),
            htmlUrl: Uri.parse(
              'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.3',
            ),
          ),
        );

        // Relative redirect resolves cleanly to canonical github.com tag URL.
        handler = (request) async {
          request.response
            ..statusCode = HttpStatus.movedPermanently
            ..headers.set(
              HttpHeaders.locationHeader,
              '/Kevixx/Scandaglio/releases/tag/v0.3.4',
            );
          await request.response.close();
        };
        final relative = await reader.fetchLatestRelease();
        expect(relative?.version, SemanticVersion(0, 3, 4));
        expect(
          relative?.htmlUrl,
          Uri.https('github.com', '/Kevixx/Scandaglio/releases/tag/v0.3.4'),
        );

        // Redirect to /releases (no published releases yet) returns null.
        handler = (request) async {
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(
              HttpHeaders.locationHeader,
              'https://github.com/Kevixx/Scandaglio/releases',
            );
          await request.response.close();
        };
        expect(await reader.fetchLatestRelease(), isNull);

        // Non-semver redirect tag returns null.
        handler = (request) async {
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set(
              HttpHeaders.locationHeader,
              'https://github.com/Kevixx/Scandaglio/releases/tag/nightly',
            );
          await request.response.close();
        };
        expect(await reader.fetchLatestRelease(), isNull);
      },
    );

    test('default constructor builds rate-limit-free GitHub Releases URL', () {
      final reader = GithubReleaseFeedReader();
      expect(
        reader.endpointUri.toString(),
        'https://github.com/Kevixx/Scandaglio/releases/latest',
      );
    });
  });
}
