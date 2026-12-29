import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/sync/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_data/scandaglio_data.dart';

/// Settings card exposing destructive local-database reset and permanent
/// Supabase cloud account deletion behind explicit safety confirmations
/// (US-806).
class DataPrivacyCard extends ConsumerWidget {
  const DataPrivacyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final status = ref.watch(cloudSyncProvider);
    final user = status.user;

    return SectionCard(
      title: l10n.dataDangerCardTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.dataResetLocalTitle,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dataResetLocalDescription,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: p.danger,
                side: BorderSide(color: p.danger.withValues(alpha: 0.45)),
              ),
              onPressed: () => _confirmResetLocal(context, ref, l10n),
              icon: const Icon(Icons.cleaning_services_outlined, size: 18),
              label: Text(l10n.dataResetLocalButton),
            ),
          ),
          if (user != null) ...[
            const SizedBox(height: 16),
            Divider(color: p.border),
            const SizedBox(height: 14),
            Text(
              l10n.dataDeleteAccountTitle,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: p.danger,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.dataDeleteAccountDescription(user.email),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.danger,
                  side: BorderSide(color: p.danger.withValues(alpha: 0.55)),
                ),
                onPressed: () => _confirmDeleteAccount(context, user.email),
                icon: const Icon(Icons.delete_forever_outlined, size: 18),
                label: Text(l10n.dataDeleteAccountButton),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmResetLocal(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final p = AppPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.dataResetLocalDialogTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(l10n.dataResetLocalDialogBody),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.dataResetLocalConfirmButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(cloudSyncProvider.notifier).resetLocalDatabase();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.dataResetLocalDoneSnack)));
  }

  Future<void> _confirmDeleteAccount(BuildContext context, String email) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final result = await showDialog<_AccountDeleteResult>(
      context: context,
      builder: (_) => _DeleteAccountDialog(email: email),
    );
    if (result == null || !context.mounted) return;

    final message = result.wipedLocal
        ? l10n.dataDeleteAccountAndLocalDoneSnack
        : l10n.dataDeleteAccountDoneSnack;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

final class _AccountDeleteResult {
  const _AccountDeleteResult({required this.wipedLocal});
  final bool wipedLocal;
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog({required this.email});

  final String email;

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _emailConfirmController = TextEditingController();
  bool _wipeLocalData = true;
  bool _deleting = false;
  String? _error;

  @override
  void dispose() {
    _emailConfirmController.dispose();
    super.dispose();
  }

  bool get _emailMatches =>
      _emailConfirmController.text.trim().toLowerCase() ==
      widget.email.trim().toLowerCase();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);

    return AlertDialog(
      title: Text(l10n.dataDeleteAccountDialogTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(top: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.dataDeleteAccountDialogBody(widget.email)),
              const SizedBox(height: 14),
              TextField(
                controller: _emailConfirmController,
                enabled: !_deleting,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                onChanged: (_) => setState(() => _error = null),
                decoration: InputDecoration(
                  labelText: l10n.dataDeleteAccountConfirmEmailLabel,
                  hintText: widget.email,
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _wipeLocalData,
                onChanged: _deleting
                    ? null
                    : (v) => setState(() => _wipeLocalData = v ?? true),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  l10n.dataDeleteAccountAlsoWipeLocal,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: p.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: p.danger),
          onPressed: (!_emailMatches || _deleting) ? null : _submit,
          child: _deleting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.dataDeleteAccountConfirmButton),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    setState(() {
      _deleting = true;
      _error = null;
    });

    final failure = await ref
        .read(cloudSyncProvider.notifier)
        .deleteAccount(wipeLocalData: _wipeLocalData);
    if (!mounted) return;

    if (failure == null) {
      Navigator.of(
        context,
      ).pop(_AccountDeleteResult(wipedLocal: _wipeLocalData));
      return;
    }

    setState(() {
      _deleting = false;
      _error = switch (failure) {
        AuthFailureCode.network => l10n.syncAuthNetworkError,
        AuthFailureCode.invalidCredentials => l10n.dataDeleteAccountReauthError,
        _ => l10n.dataDeleteAccountFailedError,
      };
    });
  }
}
