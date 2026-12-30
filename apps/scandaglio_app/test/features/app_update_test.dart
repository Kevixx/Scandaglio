import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_app/features/updates/app_update_progress.dart';
import 'package:scandaglio_app/features/updates/desktop_update_installer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

import '../helpers/test_app_harness.dart';

final class _LoopbackHttpOverrides extends HttpOverrides {}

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
        // Action buttons align to the trailing (right) edge with the primary
        // CTA placed on the far right.
        expect(
          tester.getTopRight(find.text('Update now')).dx,
          greaterThan(tester.getTopRight(find.text('Release notes')).dx),
        );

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
        expect(
          find.textContaining('Wi-Fi con la VPN WireGuard di SideStore'),
          findsOneWidget,
        );
        expect(find.text('Apri SideStore'), findsOneWidget);

        await tester.tap(find.text('Apri SideStore'));
        await tester.pumpAndSettle();
        expect(launcher.triggeredReleases, [v030]);
        expect(launcher.exitForRestartCalls, 0);
        expect(
          find.textContaining('Impossibile aprire SideStore'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows iOS Wi-Fi and WireGuard SideStore VPN note when up to date',
      (tester) async {
        final harness = TestAppHarness(
          currentAppVersion: SemanticVersion(0, 3, 0),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: FakeAppUpdateLauncher(
            platform: UpdatePlatformKind.ios,
          ),
        );
        await harness.pump(
          tester,
          initialLocation: '/settings',
          surfaceSize: const Size(390, 844),
        );

        // Up to date pill stays on the top-right corner on phone widths.
        final titleRect = tester.getRect(find.text('App & updates'));
        final pillRect = tester.getRect(find.text('Up to date'));
        expect(pillRect.center.dx, greaterThan(390 / 2));
        expect((pillRect.center.dy - titleRect.center.dy).abs(), lessThan(20));

        // Shows when the last check ran (just now -> min ago -> hours ago).
        expect(find.textContaining('Last checked: just now'), findsOneWidget);

        harness.clock.advance(const Duration(minutes: 12));
        await tester.tap(find.text('Recipes').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings').last);
        await tester.pumpAndSettle();
        expect(find.textContaining('Last checked: 12 min ago'), findsOneWidget);

        harness.clock.advance(const Duration(hours: 2));
        await tester.tap(find.text('Recipes').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings').last);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Last checked: 2 hours ago'),
          findsOneWidget,
        );

        expect(
          find.textContaining(
            'Wi-Fi with the WireGuard SideStore VPN connected, from SideStore',
          ),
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

    testWidgets(
      'shows live download, build, install, and restart progress loader on '
      'macOS, Windows, and Linux, and recovers cleanly on failure',
      (tester) async {
        final gate = Completer<UpdateLaunchOutcome>();
        UpdateProgressCallback? emitProgress;
        final launcher = FakeAppUpdateLauncher(
          platform: UpdatePlatformKind.windows,
          onTrigger: (_, onProgress) {
            emitProgress = onProgress;
            return gate.future;
          },
        );
        final harness = TestAppHarness(
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: launcher,
        );
        await harness.pump(tester, initialLocation: '/settings');

        expect(
          find.textContaining('new Windows build automatically'),
          findsOneWidget,
        );

        await tester.tap(find.text('Update now'));
        await tester.pump();

        expect(find.text('Starting updater…'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.text('Updating…'), findsWidgets);

        emitProgress!(
          const AppUpdateProgress(
            stage: UpdateStage.downloading,
            fraction: 0.5,
            receivedBytes: 10 * 1024 * 1024,
            totalBytes: 20 * 1024 * 1024,
          ),
        );
        await tester.pump();
        expect(find.text('Downloading update…'), findsOneWidget);
        expect(find.text('10.0 / 20.0 MB · 50%'), findsOneWidget);

        emitProgress!(
          const AppUpdateProgress(
            stage: UpdateStage.building,
            fraction: 0.35,
          ),
        );
        await tester.pump();
        expect(find.text('Building updated app…'), findsOneWidget);
        expect(find.text('35%'), findsOneWidget);

        emitProgress!(
          const AppUpdateProgress(stage: UpdateStage.installing),
        );
        await tester.pump();
        expect(find.text('Installing update…'), findsOneWidget);

        gate.complete(UpdateLaunchOutcome.launched);
        await tester.pumpAndSettle();
        expect(find.text('Restarting Scandaglio…'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(launcher.exitForRestartCalls, 1);
      },
    );

    testWidgets(
      'clears loader and shows inline retry error when desktop update fails '
      '(Italian locale)',
      (tester) async {
        final launcher = FakeAppUpdateLauncher(
          platform: UpdatePlatformKind.macos,
          triggerOutcome: UpdateLaunchOutcome.failed,
        );
        final harness = TestAppHarness(
          initialPreferences: const AppPreferences(locale: Locale('it')),
          currentAppVersion: SemanticVersion(0, 2, 2),
          releaseFeed: FakeReleaseFeedReader(release: v030),
          updateLauncher: launcher,
        );
        await harness.pump(tester, initialLocation: '/settings');

        await tester.tap(find.text('Aggiorna ora'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining("L'aggiornamento automatico non è andato"),
          findsOneWidget,
        );
        expect(find.text('Aggiorna ora'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(launcher.exitForRestartCalls, 0);
      },
    );
  });

  group('DesktopUpdateInstaller & AppUpdateProgress', () {
    test('parses valid, percent, failed, and invalid status lines', () {
      expect(
        AppUpdateProgress.parseStatusLine('downloading|45'),
        (
          progress: const AppUpdateProgress(
            stage: UpdateStage.downloading,
            fraction: 0.45,
          ),
          failed: false,
        ),
      );
      expect(
        AppUpdateProgress.parseStatusLine('building|'),
        (
          progress: const AppUpdateProgress(stage: UpdateStage.building),
          failed: false,
        ),
      );
      expect(
        AppUpdateProgress.parseStatusLine('restarting|1.0'),
        (
          progress: const AppUpdateProgress(
            stage: UpdateStage.restarting,
            fraction: 1,
          ),
          failed: false,
        ),
      );
      expect(
        AppUpdateProgress.parseStatusLine('failed|exit_1'),
        (progress: null, failed: true),
      );
      expect(AppUpdateProgress.parseStatusLine(''), isNull);
      expect(AppUpdateProgress.parseStatusLine('unknown|20'), isNull);
    });

    test(
      'downloadAsset streams bytes with live progress and handles 404',
      () => HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        final payload = List<int>.filled(4096, 65);
        server.listen((request) async {
          if (request.uri.path == '/ok.dmg') {
            request.response.statusCode = HttpStatus.ok;
            request.response.contentLength = payload.length;
            request.response.add(payload);
          } else {
            request.response.statusCode = HttpStatus.notFound;
          }
          await request.response.close();
        });

        final tempDir = await Directory.systemTemp.createTemp('scandaglio_dl_');
        addTearDown(() => tempDir.delete(recursive: true));

        final installer = DesktopUpdateInstaller();
        final updates = <AppUpdateProgress>[];
        final dest = File(p.join(tempDir.path, 'app.dmg'));
        final ok = await installer.downloadAsset(
          url: Uri.http(
            '${server.address.address}:${server.port}',
            '/ok.dmg',
          ),
          destination: dest,
          onProgress: updates.add,
        );

        expect(ok, isTrue);
        expect(dest.readAsBytesSync().length, payload.length);
        expect(updates.first.stage, UpdateStage.downloading);
        expect(updates.last.fraction, 1.0);
        expect(updates.last.receivedBytes, payload.length);

        final missing = File(p.join(tempDir.path, 'missing.dmg'));
        final notFound = await installer.downloadAsset(
          url: Uri.http(
            '${server.address.address}:${server.port}',
            '/missing',
          ),
          destination: missing,
        );
        expect(notFound, isFalse);
        expect(missing.existsSync(), isFalse);
      }, _LoopbackHttpOverrides()),
    );

    test(
      'runStatusTrackedScript streams stage updates and detects failure',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('scandaglio_sh_');
        addTearDown(() => tempDir.delete(recursive: true));

        final capturedPidFile = File(p.join(tempDir.path, 'captured_pid.txt'));
        final okScript = File(p.join(tempDir.path, 'ok.sh'))
          ..writeAsStringSync(
            '#!/bin/sh\n'
            r'printf "%s" "$SCANDAGLIO_APP_PID" > '
            "'${capturedPidFile.path}'\n"
            r'''
printf 'downloading|15\n' > "$SCANDAGLIO_STATUS_FILE"
sleep 0.08
printf 'building|40\n' > "$SCANDAGLIO_STATUS_FILE"
sleep 0.08
printf 'restarting|100\n' > "$SCANDAGLIO_STATUS_FILE"
''',
          );
        await Process.run('chmod', ['+x', okScript.path]);

        final installer = DesktopUpdateInstaller(
          pollInterval: const Duration(milliseconds: 25),
        );
        final stages = <UpdateStage>[];
        final ok = await installer.runStatusTrackedScript(
          scriptPath: okScript.path,
          isLinux: Platform.isLinux,
          onProgress: (p) => stages.add(p.stage),
        );
        expect(ok, isTrue);
        expect(stages, contains(UpdateStage.starting));
        expect(stages, contains(UpdateStage.restarting));
        expect(capturedPidFile.readAsStringSync().trim(), '$pid');

        final failScript = File(p.join(tempDir.path, 'fail.sh'))
          ..writeAsStringSync(r'''
#!/bin/sh
printf 'failed|boom\n' > "$SCANDAGLIO_STATUS_FILE"
exit 1
''');
        await Process.run('chmod', ['+x', failScript.path]);

        final failed = await installer.runStatusTrackedScript(
          scriptPath: failScript.path,
          isLinux: Platform.isLinux,
        );
        expect(failed, isFalse);
      },
    );
  });
}
