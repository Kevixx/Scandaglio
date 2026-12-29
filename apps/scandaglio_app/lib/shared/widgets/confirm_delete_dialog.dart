import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Confirmation dialog shown before deleting an ingredient, purchase or recipe.
Future<bool> showConfirmDeleteDialog(
  BuildContext context, {
  required String itemName,
}) async {
  final l10n = AppLocalizations.of(context)!; // App always installs l10n.
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.commonDeleteConfirmTitle(itemName)),
      content: Text(l10n.commonDeleteConfirmBody),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
