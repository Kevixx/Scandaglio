import 'package:meta/meta.dart';

/// Lifecycle stage reported while an in-app desktop update is running (US-906).
enum UpdateStage {
  /// Preparing the updater process or download.
  starting,

  /// Downloading the new release archive or pulling git changes.
  downloading,

  /// Compiling the updated release bundle (Linux source install).
  building,

  /// Extracting, verifying, or swapping the application files.
  installing,

  /// Closing this instance and relaunching the updated app.
  restarting,
}

/// Snapshot of live progress during an active desktop update (US-906).
@immutable
final class AppUpdateProgress {
  /// Creates an [AppUpdateProgress] snapshot.
  const AppUpdateProgress({
    required this.stage,
    this.fraction,
    this.receivedBytes,
    this.totalBytes,
  });

  /// Active lifecycle stage.
  final UpdateStage stage;

  /// Determinate progress in `[0.0, 1.0]`, or `null` for an indeterminate bar.
  final double? fraction;

  /// Bytes downloaded so far when streaming a release asset.
  final int? receivedBytes;

  /// Total bytes expected when known.
  final int? totalBytes;

  /// Parses one status line written by an external updater script
  /// (`stage|percent`, e.g. `downloading|45`, `building|`, `failed|reason`).
  ///
  /// Returns `null` when [raw] is empty or unrecognized.
  static ({AppUpdateProgress? progress, bool failed})? parseStatusLine(
    String raw,
  ) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('|');
    final stageName = parts.first.trim().toLowerCase();
    if (stageName == 'failed' || stageName == 'error') {
      return (progress: null, failed: true);
    }
    final stage = switch (stageName) {
      'starting' => UpdateStage.starting,
      'downloading' => UpdateStage.downloading,
      'building' => UpdateStage.building,
      'installing' => UpdateStage.installing,
      'restarting' => UpdateStage.restarting,
      _ => null,
    };
    if (stage == null) return null;

    double? fraction;
    if (parts.length >= 2 && parts[1].trim().isNotEmpty) {
      final parsed = double.tryParse(parts[1].trim());
      if (parsed != null && parsed.isFinite) {
        final normalized = parsed > 1.0 ? parsed / 100.0 : parsed;
        fraction = normalized.clamp(0.0, 1.0);
      }
    }
    return (
      progress: AppUpdateProgress(stage: stage, fraction: fraction),
      failed: false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppUpdateProgress &&
      other.stage == stage &&
      other.fraction == fraction &&
      other.receivedBytes == receivedBytes &&
      other.totalBytes == totalBytes;

  @override
  int get hashCode => Object.hash(stage, fraction, receivedBytes, totalBytes);
}
