import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:scandaglio_app/features/updates/app_update_progress.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Callback receiving live [AppUpdateProgress] updates during an installation.
typedef UpdateProgressCallback = void Function(AppUpdateProgress progress);

/// Handles streaming release downloads and detached OS self-updates on
/// macOS (`.dmg`), Windows (`.zip`), and Linux (`update-scandaglio` status
/// file tracking) with live progress reporting (US-906).
final class DesktopUpdateInstaller {
  /// Creates an installer with optional injected [httpClientFactory] and
  /// [userAgent] for tests.
  DesktopUpdateInstaller({
    HttpClient Function()? httpClientFactory,
    this.userAgent = 'Scandaglio-Updater',
    this.pollInterval = const Duration(milliseconds: 250),
    this.scriptTimeout = const Duration(minutes: 6),
  }) : _httpClientFactory = httpClientFactory ?? HttpClient.new;

  /// Asset filename published on GitHub Releases for macOS.
  static const String macosAssetName = 'Scandaglio-macOS.dmg';

  /// Asset filename published on GitHub Releases for Windows.
  static const String windowsAssetName = 'Scandaglio-Windows.zip';

  final HttpClient Function() _httpClientFactory;

  /// `User-Agent` header sent when streaming GitHub Release assets.
  final String userAgent;

  /// Interval used when polling a status file from an external updater script.
  final Duration pollInterval;

  /// Safety timeout so a stalled script cannot spin the loader indefinitely.
  final Duration scriptTimeout;

  /// Streams [url] into [destination], invoking [onProgress] as bytes arrive.
  ///
  /// Returns `true` when HTTP 200 completed and [destination] is written;
  /// returns `false` on HTTP 404/error without throwing.
  Future<bool> downloadAsset({
    required Uri url,
    required File destination,
    int? expectedBytes,
    UpdateProgressCallback? onProgress,
  }) async {
    final client = _httpClientFactory()
      ..connectionTimeout = const Duration(seconds: 20);
    IOSink? sink;
    try {
      final request = await client.getUrl(url)
        ..followRedirects = true
        ..maxRedirects = 8;
      request.headers
        ..set(HttpHeaders.userAgentHeader, userAgent)
        ..set(HttpHeaders.acceptHeader, 'application/octet-stream');

      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        return false;
      }

      final totalBytes = response.contentLength > 0
          ? response.contentLength
          : expectedBytes;
      onProgress?.call(
        AppUpdateProgress(
          stage: UpdateStage.downloading,
          fraction: totalBytes != null && totalBytes > 0 ? 0.0 : null,
          receivedBytes: 0,
          totalBytes: totalBytes,
        ),
      );

      await destination.parent.create(recursive: true);
      sink = destination.openWrite();
      var received = 0;
      var lastEmitMs = 0;
      final watch = Stopwatch()..start();

      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        final elapsed = watch.elapsedMilliseconds;
        if (elapsed - lastEmitMs >= 100 ||
            (totalBytes != null && received >= totalBytes)) {
          lastEmitMs = elapsed;
          final fraction = totalBytes != null && totalBytes > 0
              ? (received / totalBytes).clamp(0.0, 1.0)
              : null;
          onProgress?.call(
            AppUpdateProgress(
              stage: UpdateStage.downloading,
              fraction: fraction,
              receivedBytes: received,
              totalBytes: totalBytes,
            ),
          );
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;
      return received > 0;
    } on Object {
      if (sink != null) {
        await sink.close();
      }
      if (destination.existsSync()) {
        try {
          destination.deleteSync();
        } on Object {
          // Best-effort cleanup.
        }
      }
      return false;
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads `Scandaglio-macOS.dmg`, mounts it, locates the `.app` bundle,
  /// and spawns a detached helper to swap the bundle and relaunch Scandaglio.
  Future<bool> installMacosDmg({
    required ReleaseInfo release,
    UpdateProgressCallback? onProgress,
  }) async {
    final asset = release.assetNamed(macosAssetName);
    final url =
        asset?.downloadUrl ??
        _fallbackGithubAssetUrl(
          release,
          macosAssetName,
        );
    if (url == null) return false;

    final tempDir = await Directory.systemTemp.createTemp('scandaglio_upd_');
    final dmgFile = File(p.join(tempDir.path, macosAssetName));
    final mountDir = Directory(p.join(tempDir.path, 'mnt'));

    try {
      final downloaded = await downloadAsset(
        url: url,
        destination: dmgFile,
        expectedBytes: asset?.sizeBytes,
        onProgress: onProgress,
      );
      if (!downloaded) {
        await _safeDeleteDir(tempDir);
        return false;
      }

      onProgress?.call(const AppUpdateProgress(stage: UpdateStage.installing));
      await mountDir.create(recursive: true);
      final attach = await Process.run('hdiutil', [
        'attach',
        dmgFile.path,
        '-mountpoint',
        mountDir.path,
        '-nobrowse',
        '-quiet',
      ]);
      if (attach.exitCode != 0) {
        await _safeDeleteDir(tempDir);
        return false;
      }

      final appSrc = mountDir
          .listSync()
          .whereType<Directory>()
          .where((d) => d.path.endsWith('.app'))
          .firstOrNull;
      if (appSrc == null) {
        await Process.run('hdiutil', ['detach', mountDir.path, '-quiet']);
        await _safeDeleteDir(tempDir);
        return false;
      }

      final appName = p.basename(appSrc.path);
      final targetApp = _resolveMacosInstallTarget(appName);
      await Directory(p.dirname(targetApp)).create(recursive: true);

      onProgress?.call(
        const AppUpdateProgress(stage: UpdateStage.restarting, fraction: 1),
      );

      final helper = File(p.join(tempDir.path, 'swap.sh'));
      await helper.writeAsString(
        _macosSwapScript(
          oldPid: pid,
          appSrc: appSrc.path,
          targetApp: targetApp,
          mountPath: mountDir.path,
          tempPath: tempDir.path,
        ),
      );
      await Process.run('chmod', ['+x', helper.path]);
      await Process.start(
        '/bin/sh',
        [helper.path],
        mode: ProcessStartMode.detached,
      );
      return true;
    } on Object {
      await _safeDeleteDir(tempDir);
      return false;
    }
  }

  /// Downloads `Scandaglio-Windows.zip` when present on [release], extracts
  /// it, and spawns a hidden detached PowerShell helper to swap files and
  /// relaunch `scandaglio_app.exe`.
  Future<bool> installWindowsZip({
    required ReleaseInfo release,
    UpdateProgressCallback? onProgress,
  }) async {
    final asset = release.assetNamed(windowsAssetName);
    final url =
        asset?.downloadUrl ??
        _fallbackGithubAssetUrl(release, windowsAssetName);
    if (url == null) return false;

    final tempDir = await Directory.systemTemp.createTemp('scandaglio_upd_');
    final zipFile = File(p.join(tempDir.path, windowsAssetName));
    final extractDir = Directory(p.join(tempDir.path, 'extracted'));

    try {
      final downloaded = await downloadAsset(
        url: url,
        destination: zipFile,
        expectedBytes: asset?.sizeBytes,
        onProgress: onProgress,
      );
      if (!downloaded) {
        await _safeDeleteDir(tempDir);
        return false;
      }

      onProgress?.call(const AppUpdateProgress(stage: UpdateStage.installing));
      await extractDir.create(recursive: true);
      final expandCommand =
          'Expand-Archive -Force '
          '-LiteralPath ${_psQuote(zipFile.path)} '
          '-DestinationPath ${_psQuote(extractDir.path)}';
      final expand = await Process.run('powershell', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        expandCommand,
      ]);
      if (expand.exitCode != 0) {
        await _safeDeleteDir(tempDir);
        return false;
      }

      final installDir = File(Platform.resolvedExecutable).parent.path;
      final exeName = p.basename(Platform.resolvedExecutable);
      final sourceDir = _findWindowsPayloadRoot(extractDir, exeName);
      if (sourceDir == null) {
        await _safeDeleteDir(tempDir);
        return false;
      }

      onProgress?.call(
        const AppUpdateProgress(stage: UpdateStage.restarting, fraction: 1),
      );

      final helper = File(p.join(tempDir.path, 'swap.ps1'));
      await helper.writeAsString(
        _windowsSwapScript(
          oldPid: pid,
          sourceDir: sourceDir.path,
          installDir: installDir,
          exeName: exeName,
          tempPath: tempDir.path,
        ),
      );
      await Process.start(
        'powershell',
        [
          '-NoProfile',
          '-WindowStyle',
          'Hidden',
          '-ExecutionPolicy',
          'Bypass',
          '-File',
          helper.path,
        ],
        mode: ProcessStartMode.detached,
      );
      return true;
    } on Object {
      await _safeDeleteDir(tempDir);
      return false;
    }
  }

  /// Launches a detached `update-scandaglio --relaunch` script with a live
  /// `SCANDAGLIO_STATUS_FILE` and streams its progress until it reaches
  /// `restarting`, fails, exits, or times out.
  Future<bool> runStatusTrackedScript({
    required String scriptPath,
    required bool isLinux,
    UpdateProgressCallback? onProgress,
  }) async {
    final statusFileName =
        'scandaglio-update-$pid-'
        '${DateTime.now().microsecondsSinceEpoch}.status';
    final statusFile = File(p.join(Directory.systemTemp.path, statusFileName));
    try {
      onProgress?.call(const AppUpdateProgress(stage: UpdateStage.starting));
      final process = await Process.start(
        scriptPath,
        const ['--relaunch'],
        mode: ProcessStartMode.detached,
        environment: {
          'SCANDAGLIO_STATUS_FILE': statusFile.path,
          'SCANDAGLIO_APP_PID': '$pid',
        },
      );

      final deadline = DateTime.now().add(scriptTimeout);
      AppUpdateProgress? lastProgress;
      var sawStatusFile = false;
      var elapsedLoops = 0;

      while (DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(pollInterval);
        elapsedLoops++;

        if (statusFile.existsSync()) {
          sawStatusFile = true;
          final raw = statusFile.readAsStringSync();
          final parsed = AppUpdateProgress.parseStatusLine(raw);
          if (parsed != null) {
            if (parsed.failed) {
              _safeDeleteFile(statusFile);
              return false;
            }
            final next = parsed.progress;
            if (next != null && next != lastProgress) {
              lastProgress = next;
              onProgress?.call(next);
            }
            if (next?.stage == UpdateStage.restarting) {
              _safeDeleteFile(statusFile);
              return true;
            }
          }
        } else if (!sawStatusFile && elapsedLoops == 6) {
          // Older updater script that ignores SCANDAGLIO_STATUS_FILE: keep a
          // clear indeterminate loader active until it restarts the app.
          const fallback = AppUpdateProgress(stage: UpdateStage.installing);
          lastProgress = fallback;
          onProgress?.call(fallback);
        }

        if (!await _isProcessAlive(process.pid, isLinux: isLinux)) {
          // Read one final time in case the script wrote its final status just
          // before exiting.
          if (statusFile.existsSync()) {
            final finalParsed = AppUpdateProgress.parseStatusLine(
              statusFile.readAsStringSync(),
            );
            _safeDeleteFile(statusFile);
            if (finalParsed?.failed == true) return false;
            if (finalParsed?.progress != null) {
              onProgress?.call(finalParsed!.progress!); // Checked non-null.
            }
          }
          return true;
        }
      }
      _safeDeleteFile(statusFile);
      return true;
    } on Object {
      _safeDeleteFile(statusFile);
      return false;
    }
  }

  static Future<bool> _isProcessAlive(
    int targetPid, {
    required bool isLinux,
  }) async {
    if (isLinux) {
      return Directory('/proc/$targetPid').existsSync();
    }
    try {
      final result = await Process.run('kill', ['-0', '$targetPid']);
      return result.exitCode == 0;
    } on Object {
      return false;
    }
  }

  static Uri? _fallbackGithubAssetUrl(ReleaseInfo release, String assetName) {
    final uri = release.htmlUrl;
    if (uri.host != 'github.com') return null;
    final segments = uri.pathSegments;
    if (segments.length < 2) return null;
    return Uri.https(
      'github.com',
      '/${segments[0]}/${segments[1]}/releases/download/'
          '${release.tagName}/$assetName',
    );
  }

  static String _resolveMacosInstallTarget(String appName) {
    final exePath = Platform.resolvedExecutable;
    final marker = '.app${p.separator}Contents${p.separator}';
    final idx = exePath.indexOf(marker);
    if (idx != -1) {
      final bundlePath = exePath.substring(0, idx + 4);
      if (Directory(bundlePath).existsSync()) {
        return bundlePath;
      }
    }
    final systemApps = Directory('/Applications');
    if (systemApps.existsSync()) {
      try {
        File('/Applications/.scandaglio_write_probe_$pid')
          ..createSync()
          ..deleteSync();
        return p.join('/Applications', appName);
      } on Object {
        // Fall through to ~/Applications.
      }
    }
    final home = Platform.environment['HOME'] ?? '/tmp';
    return p.join(home, 'Applications', appName);
  }

  static Directory? _findWindowsPayloadRoot(
    Directory extractDir,
    String exeName,
  ) {
    if (File(p.join(extractDir.path, exeName)).existsSync()) {
      return extractDir;
    }
    for (final entity in extractDir.listSync().whereType<Directory>()) {
      if (File(p.join(entity.path, exeName)).existsSync()) {
        return entity;
      }
    }
    return null;
  }

  static String _shQuote(String value) =>
      "'${value.replaceAll("'", "'\"'\"'")}'";

  static String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";

  static String _macosSwapScript({
    required int oldPid,
    required String appSrc,
    required String targetApp,
    required String mountPath,
    required String tempPath,
  }) =>
      '''
#!/bin/sh
set -e
OLD_PID=$oldPid
APP_SRC=${_shQuote(appSrc)}
TARGET=${_shQuote(targetApp)}
MNT=${_shQuote(mountPath)}
TMP=${_shQuote(tempPath)}

cleanup() {
  hdiutil detach "\$MNT" -quiet 2>/dev/null || true
  rm -rf "\$TMP" 2>/dev/null || true
}
trap cleanup EXIT

# Wait for the running app to close its database and self-exit cleanly.
i=0
while kill -0 "\$OLD_PID" 2>/dev/null && [ "\$i" -lt 25 ]; do
  sleep 0.2
  i=\$((i + 1))
done
if kill -0 "\$OLD_PID" 2>/dev/null; then
  kill -TERM "\$OLD_PID" 2>/dev/null || true
  i=0
  while kill -0 "\$OLD_PID" 2>/dev/null && [ "\$i" -lt 15 ]; do
    sleep 0.2
    i=\$((i + 1))
  done
fi
if kill -0 "\$OLD_PID" 2>/dev/null; then
  kill -KILL "\$OLD_PID" 2>/dev/null || true
  sleep 0.2
fi

rm -rf "\$TARGET"
ditto "\$APP_SRC" "\$TARGET"
xattr -dr com.apple.quarantine "\$TARGET" 2>/dev/null || true
open "\$TARGET"
''';

  static String _windowsSwapScript({
    required int oldPid,
    required String sourceDir,
    required String installDir,
    required String exeName,
    required String tempPath,
  }) =>
      '''
\$ErrorActionPreference = 'Stop'
for (\$i = 0; \$i -lt 25; \$i++) {
  if (-not (Get-Process -Id $oldPid -ErrorAction SilentlyContinue)) { break }
  Start-Sleep -Milliseconds 200
}
if (Get-Process -Id $oldPid -ErrorAction SilentlyContinue) {
  try { Stop-Process -Id $oldPid -Force -ErrorAction SilentlyContinue } catch {}
  for (\$i = 0; \$i -lt 15; \$i++) {
    if (-not (Get-Process -Id $oldPid -ErrorAction SilentlyContinue)) { break }
    Start-Sleep -Milliseconds 200
  }
}
Copy-Item -Path (Join-Path ${_psQuote(sourceDir)} '*') -Destination ${_psQuote(installDir)} -Recurse -Force
Start-Process -FilePath (Join-Path ${_psQuote(installDir)} ${_psQuote(exeName)})
Remove-Item -LiteralPath ${_psQuote(tempPath)} -Recurse -Force -ErrorAction SilentlyContinue
''';

  static Future<void> _safeDeleteDir(Directory dir) async {
    try {
      if (dir.existsSync()) await dir.delete(recursive: true);
    } on Object {
      // Best-effort cleanup.
    }
  }

  static void _safeDeleteFile(File file) {
    try {
      if (file.existsSync()) file.deleteSync();
    } on Object {
      // Best-effort cleanup.
    }
  }
}
