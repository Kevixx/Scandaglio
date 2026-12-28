import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:scandaglio_app/features/updates/app_update_progress.dart';
import 'package:scandaglio_app/features/updates/desktop_update_installer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Platform family used to tailor the update button copy and behavior without
/// embedding `dart:io` `Platform` checks in widgets.
enum UpdatePlatformKind { macos, windows, ios, linux, other }

/// Result of attempting to trigger a platform-appropriate update action.
enum UpdateLaunchOutcome {
  /// Primary update action ran (e.g. in-app installer, `update-scandaglio`,
  /// SideStore, or browser).
  launched,

  /// Primary tool was unavailable, so the GitHub release page was opened.
  openedFallbackPage,

  /// Neither primary action nor fallback could be launched.
  failed,
}

/// Platform abstraction for triggering updates or opening a release page
/// (US-906).
abstract interface class AppUpdateLauncher {
  /// Active platform family.
  UpdatePlatformKind get platform;

  /// Triggers the preferred update action for [release], optionally streaming
  /// live [AppUpdateProgress] snapshots through [onProgress].
  Future<UpdateLaunchOutcome> triggerUpdate(
    ReleaseInfo release, {
    UpdateProgressCallback? onProgress,
  });

  /// Opens [releaseUrl] in the system browser.
  Future<bool> openReleasePage(Uri releaseUrl);

  /// Terminates the current desktop process cleanly once an updater handoff is
  /// waiting to swap/relaunch the updated build.
  Future<void> exitForRestart();
}

/// Default OS implementation backed by [DesktopUpdateInstaller] and `Process`
/// (macOS/Windows/Linux) plus the native `com.scandaglio/launcher` channel
/// (iOS).
final class PlatformAppUpdateLauncher implements AppUpdateLauncher {
  PlatformAppUpdateLauncher({DesktopUpdateInstaller? installer})
    : _installer = installer ?? DesktopUpdateInstaller();

  static const MethodChannel _iosChannel = MethodChannel(
    'com.scandaglio/launcher',
  );
  static const String _sideStoreUrl = 'sidestore://';

  final DesktopUpdateInstaller _installer;

  @override
  UpdatePlatformKind get platform {
    if (Platform.isMacOS) return UpdatePlatformKind.macos;
    if (Platform.isWindows) return UpdatePlatformKind.windows;
    if (Platform.isIOS) return UpdatePlatformKind.ios;
    if (Platform.isLinux) return UpdatePlatformKind.linux;
    return UpdatePlatformKind.other;
  }

  @override
  Future<UpdateLaunchOutcome> triggerUpdate(
    ReleaseInfo release, {
    UpdateProgressCallback? onProgress,
  }) async {
    switch (platform) {
      case UpdatePlatformKind.macos:
        if (await _installer.installMacosDmg(
          release: release,
          onProgress: onProgress,
        )) {
          return UpdateLaunchOutcome.launched;
        }
        final macScript = _findUpdaterScript();
        if (macScript != null &&
            await _installer.runStatusTrackedScript(
              scriptPath: macScript,
              isLinux: false,
              onProgress: onProgress,
            )) {
          return UpdateLaunchOutcome.launched;
        }
        return (await openReleasePage(release.htmlUrl))
            ? UpdateLaunchOutcome.openedFallbackPage
            : UpdateLaunchOutcome.failed;

      case UpdatePlatformKind.windows:
        if (await _installer.installWindowsZip(
          release: release,
          onProgress: onProgress,
        )) {
          return UpdateLaunchOutcome.launched;
        }
        return (await openReleasePage(release.htmlUrl))
            ? UpdateLaunchOutcome.openedFallbackPage
            : UpdateLaunchOutcome.failed;

      case UpdatePlatformKind.linux:
        final linuxScript = _findUpdaterScript();
        if (linuxScript != null) {
          final ok = await _installer.runStatusTrackedScript(
            scriptPath: linuxScript,
            isLinux: true,
            onProgress: onProgress,
          );
          return ok ? UpdateLaunchOutcome.launched : UpdateLaunchOutcome.failed;
        }
        return (await openReleasePage(release.htmlUrl))
            ? UpdateLaunchOutcome.openedFallbackPage
            : UpdateLaunchOutcome.failed;

      case UpdatePlatformKind.ios:
        final openedSideStore = await _openIosUrl(_sideStoreUrl);
        if (openedSideStore) return UpdateLaunchOutcome.launched;
        return (await openReleasePage(release.htmlUrl))
            ? UpdateLaunchOutcome.openedFallbackPage
            : UpdateLaunchOutcome.failed;

      case UpdatePlatformKind.other:
        return (await openReleasePage(release.htmlUrl))
            ? UpdateLaunchOutcome.launched
            : UpdateLaunchOutcome.failed;
    }
  }

  @override
  Future<bool> openReleasePage(Uri releaseUrl) async {
    try {
      if (Platform.isIOS) {
        return await _openIosUrl(releaseUrl.toString());
      }
      if (Platform.isMacOS) {
        await Process.start(
          'open',
          [releaseUrl.toString()],
          mode: ProcessStartMode.detached,
        );
        return true;
      }
      if (Platform.isWindows) {
        await Process.start(
          'cmd',
          ['/c', 'start', '', releaseUrl.toString()],
          mode: ProcessStartMode.detached,
        );
        return true;
      }
      if (Platform.isLinux) {
        await Process.start(
          'xdg-open',
          [releaseUrl.toString()],
          mode: ProcessStartMode.detached,
        );
        return true;
      }
    } on Object {
      return false;
    }
    return false;
  }

  @override
  Future<void> exitForRestart() async {
    // Allow one brief frame for the "Restarting Scandaglio…" state to paint
    // before exiting cleanly so the detached updater opens a single window.
    await Future<void>.delayed(const Duration(milliseconds: 150));
    exit(0);
  }

  String? _findUpdaterScript() {
    final home = Platform.environment['HOME'];
    final candidates = [
      if (home != null && home.isNotEmpty)
        p.join(home, '.local', 'bin', 'update-scandaglio'),
      '/usr/local/bin/update-scandaglio',
      if (Platform.isMacOS) '/opt/homebrew/bin/update-scandaglio',
    ];
    for (final candidate in candidates) {
      if (File(candidate).existsSync()) return candidate;
    }
    return null;
  }

  Future<bool> _openIosUrl(String url) async {
    try {
      final opened = await _iosChannel.invokeMethod<bool>('openUrl', {
        'url': url,
      });
      return opened ?? false;
    } on Object {
      return false;
    }
  }
}
