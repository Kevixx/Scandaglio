import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:test/test.dart';

final class _FakeFeed implements ReleaseFeedReader {
  _FakeFeed(this.release);

  final ReleaseInfo? release;

  @override
  Future<ReleaseInfo?> fetchLatestRelease() async => release;
}

void main() {
  group('SemanticVersion', () {
    test('parses standard, v-prefixed, two-part, and build-tagged strings', () {
      expect(SemanticVersion.tryParse('0.2.2'), SemanticVersion(0, 2, 2));
      expect(SemanticVersion.tryParse('v0.2.2'), SemanticVersion(0, 2, 2));
      expect(SemanticVersion.tryParse('V1.4.0+42'), SemanticVersion(1, 4, 0));
      expect(SemanticVersion.tryParse(' 2.5 '), SemanticVersion(2, 5, 0));
      expect(
        SemanticVersion.tryParse('1.0.0-beta.2+99'),
        SemanticVersion(1, 0, 0, prerelease: const ['beta', '2']),
      );
    });

    test('returns null on invalid version strings', () {
      for (final raw in ['', 'abc', 'v', '1', '1.2.3.4', '-1.0.0', 'v1.a.0']) {
        expect(SemanticVersion.tryParse(raw), isNull, reason: 'input: $raw');
      }
    });

    test('rejects negative components in constructor', () {
      expect(() => SemanticVersion(-1, 0, 0), throwsArgumentError);
      expect(() => SemanticVersion(0, -1, 0), throwsArgumentError);
      expect(() => SemanticVersion(0, 0, -1), throwsArgumentError);
    });

    test('compares major, minor, patch, and prerelease per SemVer 2.0.0', () {
      final ordered = [
        '0.1.0',
        '0.2.0-alpha',
        '0.2.0-alpha.1',
        '0.2.0-alpha.beta',
        '0.2.0-beta',
        '0.2.0-beta.2',
        '0.2.0-beta.11',
        '0.2.0-rc.1',
        '0.2.0',
        '0.2.1',
        '0.2.2',
        '0.3.0',
        '1.0.0',
      ].map((s) => SemanticVersion.tryParse(s)!).toList();

      for (var i = 0; i < ordered.length; i++) {
        for (var j = 0; j < ordered.length; j++) {
          final a = ordered[i];
          final b = ordered[j];
          expect(
            a.compareTo(b).sign,
            i.compareTo(j).sign,
            reason: 'comparing $a vs $b',
          );
          expect(a.isNewerThan(b), i > j);
        }
      }
    });

    test('formats string, tag, equality, and hashCode cleanly', () {
      final stable = SemanticVersion(0, 3, 1);
      final pre = SemanticVersion(0, 3, 1, prerelease: const ['rc', '1']);
      expect(stable.toString(), '0.3.1');
      expect(stable.toTag(), 'v0.3.1');
      expect(stable.isPrerelease, isFalse);
      expect(pre.toString(), '0.3.1-rc.1');
      expect(pre.toTag(), 'v0.3.1-rc.1');
      expect(pre.isPrerelease, isTrue);
      expect(stable, equals(SemanticVersion.tryParse('v0.3.1+55')));
      expect(stable.hashCode, SemanticVersion(0, 3, 1).hashCode);
    });
  });

  group('CheckForUpdate', () {
    final release = ReleaseInfo(
      tagName: 'v0.3.0',
      version: SemanticVersion(0, 3, 0),
      htmlUrl: Uri.parse(
        'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.0',
      ),
      publishedAt: DateTime.utc(2026, 12, 25),
      releaseNotes: 'Discreet update check.',
    );

    test('returns UpdateAvailable when latest release is newer', () async {
      final useCase = CheckForUpdate(feed: _FakeFeed(release));
      final result = await useCase(currentVersion: SemanticVersion(0, 2, 2));

      expect(
        result,
        UpdateAvailable(
          currentVersion: SemanticVersion(0, 2, 2),
          latestRelease: release,
        ),
      );
      expect(
        result.hashCode,
        UpdateAvailable(
          currentVersion: SemanticVersion(0, 2, 2),
          latestRelease: release,
        ).hashCode,
      );
      expect(release.hashCode, isNonZero);
    });

    test(
      'returns UpToDate when current version equals or exceeds latest',
      () async {
        final useCase = CheckForUpdate(feed: _FakeFeed(release));

        final same = await useCase(currentVersion: SemanticVersion(0, 3, 0));
        expect(
          same,
          UpToDate(
            currentVersion: SemanticVersion(0, 3, 0),
            latestVersion: SemanticVersion(0, 3, 0),
          ),
        );
        expect(
          same.hashCode,
          UpToDate(
            currentVersion: SemanticVersion(0, 3, 0),
            latestVersion: SemanticVersion(0, 3, 0),
          ).hashCode,
        );

        final ahead = await useCase(currentVersion: SemanticVersion(0, 4, 0));
        expect(
          ahead,
          UpToDate(
            currentVersion: SemanticVersion(0, 4, 0),
            latestVersion: SemanticVersion(0, 3, 0),
          ),
        );
      },
    );

    test('returns null when feed has no release', () async {
      final useCase = CheckForUpdate(feed: _FakeFeed(null));
      final result = await useCase(currentVersion: SemanticVersion(0, 2, 2));
      expect(result, isNull);
    });

    test('resolves assets case-insensitively and '
        'compares release equality', () {
      final dmg = ReleaseAsset(
        name: 'Scandaglio-macOS.dmg',
        downloadUrl: Uri.https(
          'github.com',
          '/Kevixx/Scandaglio/releases/download/v0.3.0/Scandaglio-macOS.dmg',
        ),
        sizeBytes: 24000000,
      );
      final win = ReleaseAsset(
        name: 'Scandaglio-Windows.zip',
        downloadUrl: Uri.https(
          'github.com',
          '/Kevixx/Scandaglio/releases/download/v0.3.0/Scandaglio-Windows.zip',
        ),
      );
      final withAssets = ReleaseInfo(
        tagName: 'v0.3.0',
        version: SemanticVersion(0, 3, 0),
        htmlUrl: release.htmlUrl,
        assets: [dmg, win],
      );
      final sameCopy = ReleaseInfo(
        tagName: 'v0.3.0',
        version: SemanticVersion(0, 3, 0),
        htmlUrl: release.htmlUrl,
        assets: [dmg, win],
      );
      final differentAssets = ReleaseInfo(
        tagName: 'v0.3.0',
        version: SemanticVersion(0, 3, 0),
        htmlUrl: release.htmlUrl,
        assets: [win, dmg],
      );

      expect(withAssets.assetNamed('scandaglio-macos.dmg'), dmg);
      expect(withAssets.assetNamed('missing.zip'), isNull);
      expect(withAssets, equals(sameCopy));
      expect(withAssets.hashCode, sameCopy.hashCode);
      expect(withAssets, isNot(equals(release)));
      expect(withAssets, isNot(equals(differentAssets)));
      expect(dmg.hashCode, isNonZero);
    });
  });
}
