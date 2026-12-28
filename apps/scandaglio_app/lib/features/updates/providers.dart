import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:scandaglio_app/app/app_preferences.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_app/features/updates/app_update_progress.dart';
import 'package:scandaglio_app/features/updates/app_version.dart';
import 'package:scandaglio_core/scandaglio_core.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Current UI state for background and manual update checks (US-906).
@immutable
final class AppUpdateStatus {
  const AppUpdateStatus({
    required this.currentVersion,
    this.isChecking = false,
    this.latestRelease,
    this.upToDate = false,
    this.lastCheckedAt,
    this.checkFailed = false,
    this.progress,
    this.updateFailed = false,
  });

  /// Installed application version.
  final SemanticVersion currentVersion;

  /// Whether a manual or background version check is currently running.
  final bool isChecking;

  /// Latest release when it is strictly newer than [currentVersion].
  final ReleaseInfo? latestRelease;

  /// Whether the last successful check confirmed this build is up to date.
  final bool upToDate;

  /// Timestamp of the last completed check attempt.
  final DateTime? lastCheckedAt;

  /// Set only when a user-initiated check fails (silent checks never alarm).
  final bool checkFailed;

  /// Active download/install/restart progress while updating on desktop.
  final AppUpdateProgress? progress;

  /// Whether the most recent automatic update attempt failed.
  final bool updateFailed;

  /// Whether a newer release is available.
  bool get hasUpdate => latestRelease != null;

  /// Whether a desktop update is currently downloading, building, installing,
  /// or preparing to restart.
  bool get isUpdating => progress != null;

  AppUpdateStatus copyWith({
    SemanticVersion? currentVersion,
    bool? isChecking,
    ReleaseInfo? latestRelease,
    bool clearLatestRelease = false,
    bool? upToDate,
    DateTime? lastCheckedAt,
    bool? checkFailed,
    AppUpdateProgress? progress,
    bool clearProgress = false,
    bool? updateFailed,
  }) => AppUpdateStatus(
    currentVersion: currentVersion ?? this.currentVersion,
    isChecking: isChecking ?? this.isChecking,
    latestRelease: clearLatestRelease
        ? null
        : (latestRelease ?? this.latestRelease),
    upToDate: upToDate ?? this.upToDate,
    lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    checkFailed: checkFailed ?? this.checkFailed,
    progress: clearProgress ? null : (progress ?? this.progress),
    updateFailed: updateFailed ?? this.updateFailed,
  );
}

/// Installed app version provider (overridden in tests).
final currentAppVersionProvider = Provider<SemanticVersion>(
  (ref) => AppVersion.current,
);

/// Release feed port (overridden with an in-memory fake in tests).
final releaseFeedReaderProvider = Provider<ReleaseFeedReader>(
  (ref) => GithubReleaseFeedReader(
    userAgent: 'Scandaglio/${ref.watch(currentAppVersionProvider)}',
  ),
);

/// Platform launcher port (overridden with a fake in tests).
final appUpdateLauncherProvider = Provider<AppUpdateLauncher>(
  (ref) => PlatformAppUpdateLauncher(),
);

final appUpdateProvider =
    NotifierProvider<AppUpdateController, AppUpdateStatus>(
      AppUpdateController.new,
    );

/// Silently checks GitHub Releases on startup and throttled app resumes,
/// exposing a discreet notification when a newer version is available.
final class AppUpdateController extends Notifier<AppUpdateStatus> {
  static const Duration _staleInterval = Duration(hours: 6);

  Future<void>? _inFlight;
  bool _bootstrapped = false;

  @override
  AppUpdateStatus build() {
    final currentVersion = ref.watch(currentAppVersionProvider);
    if (!_bootstrapped) {
      _bootstrapped = true;
      unawaited(Future<void>.microtask(checkNow));
    }
    return AppUpdateStatus(currentVersion: currentVersion);
  }

  /// Checks for updates only if the last check is older than 6 hours.
  Future<void> checkIfStale() async {
    final lastChecked = state.lastCheckedAt;
    if (lastChecked != null) {
      final elapsed = ref.read(clockProvider).nowUtc().difference(lastChecked);
      if (elapsed < _staleInterval) return;
    }
    await checkNow();
  }

  /// Runs a version check against [releaseFeedReaderProvider].
  ///
  /// Background checks (`userInitiated: false`) swallow network errors quietly
  /// so offline use never shows an error banner.
  Future<void> checkNow({bool userInitiated = false}) async {
    if (_inFlight != null) return _inFlight!;

    final task = _runCheck(userInitiated: userInitiated);
    _inFlight = task;
    try {
      await task;
    } finally {
      _inFlight = null;
    }
  }

  Future<void> _runCheck({required bool userInitiated}) async {
    if (userInitiated) {
      state = state.copyWith(isChecking: true, checkFailed: false);
    }
    final useCase = CheckForUpdate(feed: ref.read(releaseFeedReaderProvider));
    final now = ref.read(clockProvider).nowUtc();

    try {
      final result = await useCase(currentVersion: state.currentVersion);
      if (!ref.mounted) return;
      switch (result) {
        case UpdateAvailable(:final latestRelease):
          state = state.copyWith(
            isChecking: false,
            latestRelease: latestRelease,
            upToDate: false,
            lastCheckedAt: now,
            checkFailed: false,
          );
        case UpToDate():
          state = state.copyWith(
            isChecking: false,
            clearLatestRelease: true,
            upToDate: true,
            lastCheckedAt: now,
            checkFailed: false,
          );
        case null:
          state = state.copyWith(
            isChecking: false,
            clearLatestRelease: true,
            upToDate: true,
            lastCheckedAt: now,
            checkFailed: false,
          );
      }
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(
        isChecking: false,
        checkFailed: userInitiated,
      );
    }
  }

  /// Dismisses the discreet navigation indicator for the currently available
  /// tag; it will automatically reappear when a newer tag is released.
  Future<void> dismissIndicator() async {
    final tag = state.latestRelease?.tagName;
    if (tag == null) return;
    await ref.read(appPreferencesProvider.notifier).setDismissedUpdateTag(tag);
  }

  /// Triggers the platform-appropriate update action for the latest release,
  /// updating [AppUpdateStatus.progress] live on desktop platforms.
  Future<UpdateLaunchOutcome> triggerUpdate() async {
    final release = state.latestRelease;
    if (release == null) return UpdateLaunchOutcome.failed;
    if (state.isUpdating) return UpdateLaunchOutcome.launched;

    final launcher = ref.read(appUpdateLauncherProvider);
    final isDesktop =
        launcher.platform == UpdatePlatformKind.macos ||
        launcher.platform == UpdatePlatformKind.windows ||
        launcher.platform == UpdatePlatformKind.linux;

    if (isDesktop) {
      state = state.copyWith(
        progress: const AppUpdateProgress(stage: UpdateStage.starting),
        updateFailed: false,
      );
    } else {
      state = state.copyWith(updateFailed: false);
    }

    final outcome = await launcher.triggerUpdate(
      release,
      onProgress: (progress) {
        if (!ref.mounted) return;
        state = state.copyWith(progress: progress, updateFailed: false);
      },
    );
    if (!ref.mounted) return outcome;

    switch (outcome) {
      case UpdateLaunchOutcome.launched:
        if (isDesktop) {
          state = state.copyWith(
            progress: const AppUpdateProgress(
              stage: UpdateStage.restarting,
              fraction: 1,
            ),
            updateFailed: false,
          );
          await _closeDatabaseSafely();
          await launcher.exitForRestart();
        } else {
          state = state.copyWith(clearProgress: true, updateFailed: false);
        }
      case UpdateLaunchOutcome.openedFallbackPage:
        state = state.copyWith(clearProgress: true, updateFailed: false);
      case UpdateLaunchOutcome.failed:
        state = state.copyWith(clearProgress: true, updateFailed: true);
    }
    return outcome;
  }

  Future<void> _closeDatabaseSafely() async {
    final db = ref.read(syncDatabaseProvider);
    if (db == null) return;
    try {
      await db.close().timeout(const Duration(seconds: 2));
    } on Object {
      // Never block restart handoff if a stream subscription is still closing.
    }
  }

  /// Opens the GitHub Release page for the latest release.
  Future<bool> openReleasePage() async {
    final release = state.latestRelease;
    if (release == null) return false;
    return ref.read(appUpdateLauncherProvider).openReleasePage(release.htmlUrl);
  }
}
