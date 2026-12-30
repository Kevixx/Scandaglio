import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';

/// Clean bordered card with generous culinary-ledger padding.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.child,
    this.title,
    this.trailing,
    this.headerStackBelow = 380,
    this.stackedTrailingAlignment = CrossAxisAlignment.start,
    super.key,
  });

  final String? title;
  final Widget? trailing;
  final double headerStackBelow;
  final CrossAxisAlignment stackedTrailingAlignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 420;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      padding: EdgeInsetsDirectional.all(isCompact ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || trailing != null) ...[
            if (title != null)
              ResponsiveHeader(
                stackBelow: headerStackBelow,
                stackedTrailingAlignment: stackedTrailingAlignment,
                leading: Text(
                  title!, // Checked non-null above.
                  style: theme.textTheme.titleMedium,
                ),
                trailing: trailing,
              )
            else
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing,
              ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}
