import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Clean empty state card with optional brand mark or icon and primary CTA.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.body,
    this.leading,
    this.primaryAction,
    this.secondaryAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? leading;
  final Widget? primaryAction;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 480;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.all(isCompact ? 16 : 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: EdgeInsetsDirectional.all(isCompact ? 20 : 28),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                leading ??
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: p.accentSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, size: 28, color: p.accent),
                    ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: p.inkMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (primaryAction != null || secondaryAction != null) ...[
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [?primaryAction, ?secondaryAction],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
