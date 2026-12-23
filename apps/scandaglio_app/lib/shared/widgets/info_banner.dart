import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Calm contextual explanation strip with a one-tap link to the Guide screen.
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
    final p = AppPalette.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: p.accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.lightbulb_outline, size: 16, color: p.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: p.inkMuted,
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
