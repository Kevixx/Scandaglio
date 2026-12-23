import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';

/// Dedicated "How it works" & Formulas reference screen explaining the
/// difference between Ingredients, Purchases, Recipes, and every formula.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.

    return Scaffold(
      appBar: AppBar(title: Text(l10n.guideTitle)),
      body: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: const EdgeInsetsDirectional.all(16),
            children: [
              SectionCard(
                title: l10n.guideWorkflowHeading,
                child: Column(
                  children: [
                    _StepTile(
                      icon: Icons.kitchen_outlined,
                      title: l10n.guideStep1Title,
                      body: l10n.guideStep1Body,
                    ),
                    const Divider(height: 20),
                    _StepTile(
                      icon: Icons.shopping_cart_outlined,
                      title: l10n.guideStep2Title,
                      body: l10n.guideStep2Body,
                    ),
                    const Divider(height: 20),
                    _StepTile(
                      icon: Icons.menu_book_outlined,
                      title: l10n.guideStep3Title,
                      body: l10n.guideStep3Body,
                    ),
                    const Divider(height: 20),
                    _StepTile(
                      icon: Icons.sell_outlined,
                      title: l10n.guideStep4Title,
                      body: l10n.guideStep4Body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: l10n.guideFormulasHeading,
                child: Column(
                  children: [
                    _FormulaBlock(
                      title: l10n.guideFormulaPaidUnitTitle,
                      expression: l10n.guideFormulaPaidUnitExpr,
                      example: l10n.guideFormulaPaidUnitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaUsableUnitTitle,
                      expression: l10n.guideFormulaUsableUnitExpr,
                      example: l10n.guideFormulaUsableUnitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaPlateCostTitle,
                      expression: l10n.guideFormulaPlateCostExpr,
                      example: l10n.guideFormulaPlateCostExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaSuggestPriceTitle,
                      expression: l10n.guideFormulaSuggestPriceExpr,
                      example: l10n.guideFormulaSuggestPriceExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaProfitTitle,
                      expression: l10n.guideFormulaProfitExpr,
                      example: l10n.guideFormulaProfitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaStockTitle,
                      expression: l10n.guideFormulaStockExpr,
                      example: l10n.guideFormulaStockExample,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormulaBlock extends StatelessWidget {
  const _FormulaBlock({
    required this.title,
    required this.expression,
    required this.example,
  });

  final String title;
  final String expression;
  final String example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            expression,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            example,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
