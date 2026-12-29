import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Maps a domain [AuthFailureCode] to its localized user-facing message.
String localizeAuthFailure(AppLocalizations l10n, AuthFailureCode code) =>
    switch (code) {
      AuthFailureCode.invalidCredentials => l10n.syncAuthInvalidCredentials,
      AuthFailureCode.emailNotConfirmed => l10n.syncAuthEmailNotConfirmed,
      AuthFailureCode.userAlreadyExists => l10n.syncAuthUserAlreadyExists,
      AuthFailureCode.weakPassword => l10n.syncAuthWeakPassword,
      AuthFailureCode.samePassword => l10n.syncAuthSamePassword,
      AuthFailureCode.invalidEmail => l10n.syncAuthInvalidEmail,
      AuthFailureCode.rateLimited => l10n.syncAuthRateLimited,
      AuthFailureCode.network => l10n.syncAuthNetworkError,
      AuthFailureCode.notConfigured => l10n.syncAuthNotConfigured,
      AuthFailureCode.unknown => l10n.syncAuthUnknownError,
    };

/// Opens a dialog to request a Supabase password-reset email, returning the
/// submitted email address on success or `null` if cancelled.
Future<String?> showForgotPasswordDialog(
  BuildContext context, {
  String initialEmail = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _ForgotPasswordDialog(initialEmail: initialEmail),
);

/// Opens a dialog allowing a signed-in user to change their password directly,
/// returning `true` when the password was updated.
Future<bool?> showChangePasswordDialog(BuildContext context) =>
    showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );

class _ForgotPasswordDialog extends ConsumerStatefulWidget {
  const _ForgotPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  ConsumerState<_ForgotPasswordDialog> createState() =>
      _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<_ForgotPasswordDialog> {
  late final TextEditingController _emailController;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    return AlertDialog(
      title: Text(l10n.syncForgotPasswordDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(top: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.syncForgotPasswordDialogBody,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ValidationBanner(messages: [_error!]),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _emailController,
                enabled: !_sending,
                autofocus: widget.initialEmail.isEmpty,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: l10n.syncEmailLabel),
              ),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _submit,
          child: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.syncForgotPasswordSendButton),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = l10n.syncAuthInvalidEmail);
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });
    final failure = await ref
        .read(cloudSyncProvider.notifier)
        .resetPassword(email: email);
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _sending = false;
        _error = localizeAuthFailure(l10n, failure);
      });
      return;
    }
    Navigator.of(context).pop(email);
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    return AlertDialog(
      title: Text(l10n.syncChangePasswordDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(top: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                ValidationBanner(messages: [_error!]),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _newController,
                enabled: !_saving,
                autofocus: true,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.syncNewPasswordLabel,
                  suffixIcon: IconButton(
                    tooltip: _obscure
                        ? l10n.syncShowPasswordTooltip
                        : l10n.syncHidePasswordTooltip,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmController,
                enabled: !_saving,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.syncConfirmPasswordLabel,
                ),
              ),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final next = _newController.text;
    final confirm = _confirmController.text;
    if (next.length < 6) {
      setState(() => _error = l10n.syncAuthWeakPassword);
      return;
    }
    if (next != confirm) {
      setState(() => _error = l10n.syncPasswordMismatchError);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final failure = await ref
        .read(cloudSyncProvider.notifier)
        .updatePassword(newPassword: next);
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = localizeAuthFailure(l10n, failure);
      });
      return;
    }
    Navigator.of(context).pop(true);
  }
}
