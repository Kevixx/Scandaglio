import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/sync/presentation/password_dialogs.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

enum _AuthMode { signIn, signUp }

/// Account sign-in/sign-up, sync status, and manual Sync Now card displayed
/// inside Settings (US-802/803). Connection credentials come strictly from
/// `.env` / `--dart-define` (never shown as developer inputs in the UI).
class AccountSyncCard extends ConsumerStatefulWidget {
  const AccountSyncCard({super.key});

  @override
  ConsumerState<AccountSyncCard> createState() => _AccountSyncCardState();
}

class _AccountSyncCardState extends ConsumerState<AccountSyncCard> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _AuthMode _mode = _AuthMode.signIn;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final status = ref.watch(cloudSyncProvider);

    return SectionCard(
      title: l10n.syncCardTitle,
      headerStackBelow: 250,
      stackedTrailingAlignment: CrossAxisAlignment.end,
      trailing: _SyncStatusPill(status: status),
      child: status.isSignedIn
          ? _buildSignedInBody(context, l10n, status)
          : status.isConfigured
          ? _buildSignedOutBody(context, l10n)
          : _buildNotConfiguredBody(context, l10n),
    );
  }

  Widget _buildNotConfiguredBody(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final p = AppPalette.of(context);
    return _NoticeBox(
      message: l10n.syncNotEnabledNotice,
      icon: Icons.cloud_off_outlined,
      background: p.surfaceSubtle,
      foreground: p.inkMuted,
    );
  }

  Widget _buildSignedInBody(
    BuildContext context,
    AppLocalizations l10n,
    SyncStatus status,
  ) {
    final p = AppPalette.of(context);
    final dateFmt = DateFormatter(l10n.localeName);
    final lastSyncedLabel = status.lastSyncedAt == null
        ? l10n.syncNeverSynced
        : l10n.syncLastSyncedAt(dateFmt.formatDateTime(status.lastSyncedAt!));
    final syncing = status.phase == SyncPhase.syncing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.cloud_done_outlined, size: 20, color: p.positive),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.syncSignedInAs(status.user!.email),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lastSyncedLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (status.phase == SyncPhase.offline) ...[
          const SizedBox(height: 12),
          _NoticeBox(
            message: l10n.syncOfflineNotice,
            icon: Icons.cloud_off_outlined,
            background: p.warningSoft,
            foreground: p.warning,
          ),
        ] else if (status.phase == SyncPhase.error) ...[
          const SizedBox(height: 12),
          ValidationBanner(messages: [l10n.syncRemoteError]),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.tonalIcon(
              onPressed: syncing ? null : _syncNow,
              icon: syncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded, size: 18),
              label: Text(
                syncing ? l10n.syncStatusSyncing : l10n.syncNowButton,
              ),
            ),
            OutlinedButton.icon(
              onPressed: syncing ? null : _changePassword,
              icon: const Icon(Icons.key_outlined, size: 18),
              label: Text(l10n.syncChangePasswordButton),
            ),
            OutlinedButton.icon(
              onPressed: syncing ? null : _signOut,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(l10n.syncSignOutButton),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSignedOutBody(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.syncCardSubtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        SegmentedButton<_AuthMode>(
          segments: [
            ButtonSegment(
              value: _AuthMode.signIn,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.syncModeSignIn,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
            ButtonSegment(
              value: _AuthMode.signUp,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.syncModeSignUp,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (selection) => setState(() {
            _mode = selection.first;
            _errorMessage = null;
            _infoMessage = null;
          }),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          ValidationBanner(messages: [_errorMessage!]),
        ],
        if (_infoMessage != null) ...[
          const SizedBox(height: 12),
          _NoticeBox(
            message: _infoMessage!,
            icon: Icons.mark_email_read_outlined,
            background: p.positiveSoft,
            foreground: p.positive,
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.syncEmailLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          autofillHints: _mode == _AuthMode.signIn
              ? const [AutofillHints.password]
              : const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitAuth(),
          decoration: InputDecoration(
            labelText: l10n.syncPasswordLabel,
            suffixIcon: IconButton(
              tooltip: _obscurePassword
                  ? l10n.syncShowPasswordTooltip
                  : l10n.syncHidePasswordTooltip,
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: _submitting ? null : _submitAuth,
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _mode == _AuthMode.signIn
                          ? l10n.syncSignInButton
                          : l10n.syncSignUpButton,
                    ),
            ),
            if (_mode == _AuthMode.signIn)
              TextButton(
                onPressed: _submitting ? null : _openForgotPassword,
                child: Text(l10n.syncForgotPasswordButton),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _submitAuth() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = l10n.syncEmailPasswordRequired;
        _infoMessage = null;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    final notifier = ref.read(cloudSyncProvider.notifier);
    final result = _mode == _AuthMode.signIn
        ? await notifier.signIn(email: email, password: password)
        : await notifier.signUp(email: email, password: password);

    if (!mounted) return;
    switch (result) {
      case AuthSignedIn():
        _passwordController.clear();
        setState(() => _submitting = false);
      case AuthConfirmationRequired(:final email):
        _passwordController.clear();
        setState(() {
          _submitting = false;
          _mode = _AuthMode.signIn;
          _infoMessage = l10n.syncConfirmationRequired(email);
        });
      case AuthFailure(:final code):
        setState(() {
          _submitting = false;
          _errorMessage = localizeAuthFailure(l10n, code);
        });
    }
  }

  Future<void> _openForgotPassword() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final sentEmail = await showForgotPasswordDialog(
      context,
      initialEmail: _emailController.text.trim(),
    );
    if (!mounted || sentEmail == null) return;
    _emailController.text = sentEmail;
    setState(() {
      _errorMessage = null;
      _infoMessage = l10n.syncResetEmailSentNotice(sentEmail);
    });
  }

  Future<void> _changePassword() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final updated = await showChangePasswordDialog(context);
    if (!mounted || updated != true) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.syncPasswordUpdatedSnack)));
  }

  Future<void> _syncNow() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final ok = await ref.read(cloudSyncProvider.notifier).syncNow();
    if (!mounted || !ok) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.syncCompletedSnack)));
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    await ref.read(cloudSyncProvider.notifier).signOut();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.syncSignedOutSnack)));
  }
}

class _SyncStatusPill extends StatelessWidget {
  const _SyncStatusPill({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final (label, fg, bg) = !status.isSignedIn
        ? (l10n.syncStatusSignedOut, p.inkMuted, p.surfaceSubtle)
        : switch (status.phase) {
            SyncPhase.syncing => (
              l10n.syncStatusSyncing,
              p.accent,
              p.accentSoft,
            ),
            SyncPhase.synced => (
              l10n.syncStatusSynced,
              p.positive,
              p.positiveSoft,
            ),
            SyncPhase.offline => (
              l10n.syncStatusOffline,
              p.warning,
              p.warningSoft,
            ),
            SyncPhase.error => (l10n.syncStatusError, p.danger, p.dangerSoft),
            SyncPhase.idle => (
              l10n.syncStatusSynced,
              p.positive,
              p.positiveSoft,
            ),
          };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({
    required this.message,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String message;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(12),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: foreground.withValues(alpha: 0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: foreground),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: foreground),
          ),
        ),
      ],
    ),
  );
}
