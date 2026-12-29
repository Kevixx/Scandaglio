import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Shared inline container for in-place create/edit forms inside lists and
/// detail screens (replacing floating modal overlay dialogs).
class InlineEditorCard extends StatelessWidget {
  const InlineEditorCard({
    required this.title,
    required this.child,
    required this.onCancel,
    this.onSave,
    this.saving = false,
    this.saveLabel,
    this.leadingIcon,
    this.headerActions = const [],
    this.leadingFooterAction,
    this.showFooter = true,
    this.subtle = false,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool saving;
  final String? saveLabel;
  final IconData? leadingIcon;
  final List<Widget> headerActions;
  final Widget? leadingFooterAction;
  final bool showFooter;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 560;
    final pad = isCompact ? 16.0 : 20.0;

    return Container(
      decoration: BoxDecoration(
        color: subtle ? p.surfaceSubtle : p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: p.accent.withValues(alpha: subtle ? 0.35 : 0.48),
          width: 1.4,
        ),
      ),
      padding: EdgeInsetsDirectional.all(pad),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 20, color: p.accent),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...headerActions,
              IconButton(
                tooltip: l10n.commonCancel,
                onPressed: saving ? null : onCancel,
                icon: Semantics(
                  label: l10n.commonCancel,
                  child: const Icon(Icons.close_rounded, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
          if (showFooter) ...[
            const SizedBox(height: 16),
            if (leadingFooterAction == null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: saving ? null : onCancel,
                    child: Text(l10n.commonCancel),
                  ),
                  if (onSave != null)
                    FilledButton(
                      onPressed: saving ? null : onSave,
                      child: Text(saveLabel ?? l10n.commonSave),
                    ),
                ],
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  leadingFooterAction!,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        onPressed: saving ? null : onCancel,
                        child: Text(l10n.commonCancel),
                      ),
                      if (onSave != null)
                        FilledButton(
                          onPressed: saving ? null : onSave,
                          child: Text(saveLabel ?? l10n.commonSave),
                        ),
                    ],
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
