import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Concise contextual explanation shown at the top of a screen, with an
/// optional one-tap link to the full How it works & Formulas guide.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    required this.message,
    this.showGuideLink = true,
    super.key,
  });

  final String message;
  final bool showGuideLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
          if (showGuideLink) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => context.go('/guide'),
              child: Text(l10n.commonLearnHow),
            ),
          ],
        ],
      ),
    );
  }
}
