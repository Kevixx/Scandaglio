import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

import '../helpers/test_app_harness.dart';

void main() {
  final v030 = ReleaseInfo(
    tagName: 'v0.3.0',
    version: SemanticVersion(0, 3, 0),
    htmlUrl: Uri.parse(
      'https://github.com/Kevixx/Scandaglio/releases/tag/v0.3.0',
    ),
    publishedAt: DateTime.utc(2026, 12, 25),
  );

  group('Discreet in-app version check & update actions (US-906)', () {
    testWidgets(
      'shows discreet sidebar pill when newer version exists, opens Settings '
      'on tap, and persists dismissal',
      (tester) async {
        final launcher = FakeAppUpdateLauncher(
          platform: UpdatePlatformKind.macos,
        );
        final harness = TestAppHarness(
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: launcher,
        );
        await harness.pump(tester);

        // Discreet single-line pill appears in the desktop sidebar.
        expect(find.text('v0.3.0 available'), findsOneWidget);

        // Tapping it opens Settings with App & updates right at the top.
        await tester.tap(find.text('v0.3.0 available'));
        await tester.pumpAndSettle();

        expect(find.text('App & updates'), findsOneWidget);
        expect(find.text('Installed version v0.2.2'), findsOneWidget);
        expect(find.text('Scandaglio v0.3.0 is ready'), findsOneWidget);
        expect(find.text('Update now'), findsOneWidget);
        // Check now disappears once an update is already detected.
        expect(find.text('Check now'), findsNothing);

        // Tapping Update now runs macOS updater and shows snackbar.
        await tester.tap(find.text('Update now'));
        await tester.pumpAndSettle();
        expect(launcher.triggeredReleases, [v030]);
        expect(
          find.textContaining('Updating Scandaglio'),
          findsOneWidget,
        );

        // Secondary Release notes button opens release URL.
        await tester.tap(find.text('Release notes'));
        await tester.pumpAndSettle();
        expect(launcher.openedUrls, [v030.htmlUrl]);

        // Dismissing the discreet sidebar pill hides it & persists preference.
        await tester.tap(find.byTooltip('Dismiss update notice'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Dismiss update notice'), findsNothing);
        expect(
          (await harness.preferencesStore.load()).dismissedUpdateTag,
          'v0.3.0',
        );
        // Settings card still stays accessible even after dismissing the pill.
        expect(find.text('Scandaglio v0.3.0 is ready'), findsOneWidget);
      },
    );

    testWidgets(
      'hides discreet indicator when up to date and stays silent on background '
      'offline errors, while manual Check now reports failure calmly',
      (tester) async {
        final feed = FakeReleaseFeedReader(
          error: Exception('offline'),
        );
        final harness = TestAppHarness(
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: feed,
        );
        await harness.pump(tester, initialLocation: '/settings');

        // App & updates stays permanently at the top of Settings (no jump).
        expect(find.byTooltip('Dismiss update notice'), findsNothing);
        expect(find.text('App & updates'), findsOneWidget);
        final topBeforeCheck = tester.getTopLeft(find.text('App & updates')).dy;
        expect(
          find.textContaining("Couldn't reach GitHub"),
          findsNothing,
        );

        // User-initiated Check now shows a calm inline notice while offline.
        await tester.tap(find.text('Check now'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining("Couldn't reach GitHub"),
          findsOneWidget,
        );

        // Once back online at same version, shows Up to date pill.
        feed
          ..error = null
          ..release = ReleaseInfo(
            tagName: 'v0.2.2',
            version: SemanticVersion(0, 2, 2),
            htmlUrl: Uri.parse(
              'https://github.com/Kevixx/Scandaglio/releases/tag/v0.2.2',
            ),
          );
        await tester.tap(find.text('Check now'));
        await tester.pumpAndSettle();
        expect(find.text('Up to date'), findsOneWidget);
        expect(find.text('Check now'), findsOneWidget);
        expect(find.textContaining("Couldn't reach GitHub"), findsNothing);

        // When a newer version is detected via Check now, the card stays in the
        // exact same top position and Check now disappears.
        feed.release = v030;
        await tester.tap(find.text('Check now'));
        await tester.pumpAndSettle();
        expect(find.text('Scandaglio v0.3.0 is ready'), findsOneWidget);
        expect(find.text('Check now'), findsNothing);
        expect(
          tester.getTopLeft(find.text('App & updates')).dy,
          topBeforeCheck,
        );
      },
    );

    testWidgets(
      'shows discreet badge on iPhone Italian bottom nav and SideStore update '
      'action without overflow',
      (tester) async {
        final launcher = FakeAppUpdateLauncher(
          platform: UpdatePlatformKind.ios,
          triggerOutcome: UpdateLaunchOutcome.openedFallbackPage,
        );
        final harness = TestAppHarness(
          initialPreferences: const AppPreferences(locale: Locale('it')),
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: launcher,
        );
        await harness.pump(tester, surfaceSize: const Size(390, 844));

        // Phone bottom bar carries semantic badge notice on Impostazioni.
        expect(
          find.bySemanticsLabel(
            'Impostazioni, Aggiornamento v0.3.0 disponibile',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Impostazioni'));
        await tester.pumpAndSettle();

        expect(find.text('App e aggiornamenti'), findsOneWidget);
        expect(find.text('Scandaglio v0.3.0 è pronto'), findsOneWidget);
        expect(find.text('Apri SideStore'), findsOneWidget);

        await tester.tap(find.text('Apri SideStore'));
        await tester.pumpAndSettle();
        expect(launcher.triggeredReleases, [v030]);
        expect(
          find.textContaining('Impossibile aprire SideStore'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows Linux Update now button, release notes, and copyable global '
      'update-scandaglio command',
      (tester) async {
        String? copiedText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText =
                  (call.arguments as Map<Object?, Object?>)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );

        final launcher = FakeAppUpdateLauncher();
        final harness = TestAppHarness(
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: launcher,
        );
        await harness.pump(tester, initialLocation: '/settings');

        expect(find.text('Update now'), findsOneWidget);
        expect(find.text('Release notes'), findsOneWidget);
        expect(find.text('update-scandaglio'), findsOneWidget);

        await tester.tap(find.text('Update now'));
        await tester.pumpAndSettle();
        expect(launcher.triggeredReleases, [v030]);
        expect(
          find.textContaining('Updating Scandaglio'),
          findsOneWidget,
        );

        await tester.tap(find.text('Release notes'));
        await tester.pumpAndSettle();
        expect(launcher.openedUrls, [v030.htmlUrl]);

        await tester.tap(find.byTooltip('Copy command'));
        await tester.pumpAndSettle();
        expect(copiedText, 'update-scandaglio');
        expect(
          find.text('Update command copied to clipboard.'),
          findsOneWidget,
        );
      },
    );
  });
}
