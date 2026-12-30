import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/updates/app_update_launcher.dart';
import 'package:scandaglio_app/features/updates/app_update_progress.dart';
import 'package:scandaglio_app/features/updates/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';

/// Compact card inside Settings showing the installed version, discreet update
/// status, live desktop update loader, and platform-specific update action
/// (US-906).
class AppUpdateCard extends ConsumerWidget {
  const AppUpdateCard({super.key});

  static const String _linuxUpdateCommand = 'update-scandaglio';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Re-evaluate relative "Last checked" age whenever the Settings tab
    // becomes active again inside StatefulShellRoute.indexedStack.
    TickerMode.valuesOf(context);
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final status = ref.watch(appUpdateProvider);
    final platform = ref.watch(appUpdateLauncherProvider).platform;
    final nowUtc = ref.read(clockProvider).nowUtc();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final release = status.latestRelease;
    final progress = status.progress;
    final isRestarting = progress?.stage == UpdateStage.restarting;
    final lastCheckedLabel = status.lastCheckedAt == null
        ? null
        : _formatLastChecked(
            l10n: l10n,
            locale: locale,
            checkedAtUtc: status.lastCheckedAt!,
            nowUtc: nowUtc,
          );

    return SectionCard(
      title: l10n.updateCardTitle,
      headerStackBelow: 250,
      stackedTrailingAlignment: CrossAxisAlignment.end,
      trailing: _buildStatusPill(l10n, status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponsiveHeader(
            stackBelow: 250,
            stackedTrailingAlignment: CrossAxisAlignment.end,
            leading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.updateCurrentVersionLabel(status.currentVersion.toTag()),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (lastCheckedLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    lastCheckedLabel,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.inkMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
            trailing: release == null
                ? TextButton.icon(
                    onPressed: status.isChecking
                        ? null
                        : () => ref
                              .read(appUpdateProvider.notifier)
                              .checkNow(userInitiated: true),
                    icon: status.isChecking
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(l10n.updateCheckNowButton),
                  )
                : null,
          ),
          if (platform == UpdatePlatformKind.ios && release == null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.updateIosRequirementsNote,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
          ],
          if (status.checkFailed) ...[
            const SizedBox(height: 8),
            Text(
              l10n.updateCheckFailedNotice,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.warning),
            ),
          ],
          if (release != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsetsDirectional.all(14),
              decoration: BoxDecoration(
                color: p.accentSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.accent.withValues(alpha: 0.28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.updateAvailableHeadline(release.tagName),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: p.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _platformHint(l10n, platform),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 12),
                    _UpdateProgressPanel(progress: progress),
                  ],
                  if (status.updateFailed) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.updateFailedInlineNotice,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: p.danger),
                    ),
                  ],
                  if (platform == UpdatePlatformKind.linux) ...[
                    const SizedBox(height: 10),
                    _LinuxCommandChip(
                      command: _linuxUpdateCommand,
                      copyTooltip: l10n.updateCopyCommandTooltip,
                      copiedMessage: l10n.updateCommandCopiedSnack,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (platform != UpdatePlatformKind.other)
                        OutlinedButton.icon(
                          onPressed: () => ref
                              .read(appUpdateProvider.notifier)
                              .openReleasePage(),
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: Text(l10n.updateReleaseNotesButton),
                        ),
                      FilledButton.icon(
                        onPressed: status.isUpdating
                            ? null
                            : () => _handleUpdateTap(
                                context,
                                ref,
                                l10n,
                                platform,
                              ),
                        icon: status.isUpdating
                            ? (isRestarting
                                  ? const Icon(
                                      Icons.restart_alt_rounded,
                                      size: 18,
                                    )
                                  : const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ))
                            : Icon(_platformIcon(platform), size: 18),
                        label: Text(
                          status.isUpdating
                              ? l10n.updateStatusUpdating
                              : _platformButtonLabel(l10n, platform),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _formatLastChecked({
    required AppLocalizations l10n,
    required String locale,
    required DateTime checkedAtUtc,
    required DateTime nowUtc,
  }) {
    final fmt = DateFormatter(locale);
    final diff = nowUtc.difference(checkedAtUtc);
    final time = fmt.formatTime(checkedAtUtc);
    if (diff.isNegative || diff.inMinutes < 1) {
      return l10n.updateLastCheckedJustNow(time);
    }
    if (diff.inHours < 1) {
      return l10n.updateLastCheckedMinutesAgo(diff.inMinutes, time);
    }
    if (diff.inHours < 24) {
      return l10n.updateLastCheckedHoursAgo(diff.inHours, time);
    }
    return l10n.updateLastCheckedAt(fmt.formatDateTime(checkedAtUtc));
  }

  Widget _buildStatusPill(AppLocalizations l10n, AppUpdateStatus status) {
    if (status.isUpdating) {
      return StatusPill(
        label: l10n.updateStatusUpdating,
        tone: PillTone.accent,
        icon: Icons.downloading_rounded,
      );
    }
    if (status.hasUpdate) {
      return StatusPill(
        label: l10n.updateStatusAvailable(status.latestRelease!.tagName),
        tone: PillTone.accent,
        icon: Icons.arrow_upward_rounded,
      );
    }
    if (status.isChecking) {
      return StatusPill(label: l10n.updateStatusChecking);
    }
    if (status.upToDate) {
      return StatusPill(
        label: l10n.updateStatusUpToDate,
        tone: PillTone.positive,
        icon: Icons.check_rounded,
      );
    }
    return StatusPill(label: status.currentVersion.toTag());
  }

  IconData _platformIcon(UpdatePlatformKind platform) => switch (platform) {
    UpdatePlatformKind.macos ||
    UpdatePlatformKind.windows ||
    UpdatePlatformKind.linux => Icons.system_update_alt_rounded,
    UpdatePlatformKind.ios ||
    UpdatePlatformKind.other => Icons.open_in_new_rounded,
  };

  String _platformButtonLabel(
    AppLocalizations l10n,
    UpdatePlatformKind platform,
  ) => switch (platform) {
    UpdatePlatformKind.macos ||
    UpdatePlatformKind.windows ||
    UpdatePlatformKind.linux => l10n.updateActionMacos,
    UpdatePlatformKind.ios => l10n.updateActionIos,
    UpdatePlatformKind.other => l10n.updateActionOpenRelease,
  };

  String _platformHint(AppLocalizations l10n, UpdatePlatformKind platform) =>
      switch (platform) {
        UpdatePlatformKind.macos => l10n.updateHintMacos,
        UpdatePlatformKind.windows => l10n.updateHintWindows,
        UpdatePlatformKind.ios => l10n.updateHintIos,
        UpdatePlatformKind.linux => l10n.updateHintLinux,
        UpdatePlatformKind.other => l10n.updateHintGeneric,
      };

  Future<void> _handleUpdateTap(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    UpdatePlatformKind platform,
  ) async {
    final outcome = await ref.read(appUpdateProvider.notifier).triggerUpdate();
    if (!context.mounted) return;

    final isDesktop =
        platform == UpdatePlatformKind.macos ||
        platform == UpdatePlatformKind.windows ||
        platform == UpdatePlatformKind.linux;
    final message = switch ((isDesktop, platform, outcome)) {
      (true, _, UpdateLaunchOutcome.launched) => l10n.updateMacosStartedSnack,
      (true, _, UpdateLaunchOutcome.openedFallbackPage) =>
        l10n.updateMacosFallbackSnack,
      (_, UpdatePlatformKind.ios, UpdateLaunchOutcome.openedFallbackPage) =>
        l10n.updateIosFallbackSnack,
      (_, _, UpdateLaunchOutcome.failed) => l10n.updateLaunchFailedSnack,
      _ => null,
    };
    if (message == null) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _UpdateProgressPanel extends StatelessWidget {
  const _UpdateProgressPanel({required this.progress});

  final AppUpdateProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final stageLabel = switch (progress.stage) {
      UpdateStage.starting => l10n.updateStageStarting,
      UpdateStage.downloading => l10n.updateStageDownloading,
      UpdateStage.building => l10n.updateStageBuilding,
      UpdateStage.installing => l10n.updateStageInstalling,
      UpdateStage.restarting => l10n.updateStageRestarting,
    };
    final detail = _detailLabel(l10n, locale);

    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponsiveHeader(
            stackBelow: 240,
            verticalGap: 4,
            leading: Text(
              stageLabel,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: p.ink),
            ),
            trailing: detail == null
                ? null
                : Text(
                    detail,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: p.accent,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.fraction,
              minHeight: 7,
              backgroundColor: p.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation(p.accent),
            ),
          ),
        ],
      ),
    );
  }

  String? _detailLabel(AppLocalizations l10n, String locale) {
    final received = progress.receivedBytes;
    final total = progress.totalBytes;
    final fraction = progress.fraction;
    final pctText = fraction == null
        ? null
        : NumberFormat.percentPattern(locale).format(fraction);

    if (received != null && total != null && total > 0) {
      final mbFmt = NumberFormat('0.0', locale);
      final receivedMb = mbFmt.format(received / (1024 * 1024));
      final totalMb = mbFmt.format(total / (1024 * 1024));
      final bytesText = l10n.updateBytesProgress(receivedMb, totalMb);
      return pctText == null ? bytesText : '$bytesText · $pctText';
    }
    return pctText;
  }
}

class _LinuxCommandChip extends StatelessWidget {
  const _LinuxCommandChip({
    required this.command,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  final String command;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              command,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: 'JetBrainsMono',
                color: p.ink,
              ),
            ),
          ),
          IconButton(
            tooltip: copyTooltip,
            icon: Icon(Icons.copy_rounded, size: 17, color: p.inkMuted),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: command));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(content: Text(copiedMessage)));
            },
          ),
        ],
      ),
    );
  }
}
