import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:scandaglio_core/scandaglio_core.dart';

/// Platform family used to tailor the update button copy and behavior without
/// embedding `dart:io` `Platform` checks in widgets.
enum UpdatePlatformKind { macos, ios, linux, other }

/// Result of attempting to trigger a platform-appropriate update action.
enum UpdateLaunchOutcome {
  /// Primary update action ran (e.g. `update-scandaglio`, SideStore, browser).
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

  /// Triggers the preferred update action for [release].
  Future<UpdateLaunchOutcome> triggerUpdate(ReleaseInfo release);

  /// Opens [releaseUrl] in the system browser.
  Future<bool> openReleasePage(Uri releaseUrl);
}

/// Default OS implementation backed by `Process` (macOS/Linux) and the native
/// `com.scandaglio/launcher` channel (iOS).
final class PlatformAppUpdateLauncher implements AppUpdateLauncher {
  const PlatformAppUpdateLauncher();

  static const MethodChannel _iosChannel = MethodChannel(
    'com.scandaglio/launcher',
  );
  static const String _sideStoreUrl = 'sidestore://';

  @override
  UpdatePlatformKind get platform {
    if (Platform.isMacOS) return UpdatePlatformKind.macos;
    if (Platform.isIOS) return UpdatePlatformKind.ios;
    if (Platform.isLinux) return UpdatePlatformKind.linux;
    return UpdatePlatformKind.other;
  }

  @override
  Future<UpdateLaunchOutcome> triggerUpdate(ReleaseInfo release) async {
    switch (platform) {
      case UpdatePlatformKind.macos:
      case UpdatePlatformKind.linux:
        final scriptPath = _findUpdaterScript();
        if (scriptPath != null) {
          try {
            await Process.start(
              scriptPath,
              const ['--relaunch'],
              mode: ProcessStartMode.detached,
            );
            return UpdateLaunchOutcome.launched;
          } on Object {
            // Fall through to opening the release page.
          }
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
