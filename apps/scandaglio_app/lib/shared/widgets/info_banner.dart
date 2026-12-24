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

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stackAction =
            showGuideLink && (constraints.maxWidth < 480 || textScale > 1.15);

        final iconBadge = Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: p.accentSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.lightbulb_outline, size: 16, color: p.accent),
        );

        final messageText = Text(
          message,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
        );

        final guideButton = TextButton(
          onPressed: () => context.go('/guide'),
          child: Text(l10n.commonLearnHow),
        );

        return Container(
          padding: EdgeInsetsDirectional.fromSTEB(
            14,
            12,
            stackAction ? 14 : 8,
            stackAction ? 6 : 12,
          ),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          child: stackAction
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        iconBadge,
                        const SizedBox(width: 12),
                        Expanded(child: messageText),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: guideButton,
                    ),
                  ],
                )
              : Row(
                  children: [
                    iconBadge,
                    const SizedBox(width: 12),
                    Expanded(child: messageText),
                    if (showGuideLink) ...[
                      const SizedBox(width: 8),
                      guideButton,
                    ],
                  ],
                ),
        );
      },
    );
  }
}
