import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_view.dart';
import 'package:scandaglio_app/features/guide/presentation/price_breakdown_chart.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/formula_caption.dart';
import 'package:scandaglio_app/shared/widgets/math_formula.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_formulas.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';

/// Dedicated "How it works" & Formulas reference screen with a visual workflow
/// diagram, price breakdown chart, area explanations, and mathematical
/// equations.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final diagramAsset = lang == 'it'
        ? 'assets/diagrams/workflow_it.mmd'
        : 'assets/diagrams/workflow_en.mmd';

    final isCompact = MediaQuery.sizeOf(context).width < 560;

    return Scaffold(
      appBar: AppBar(
        title: isCompact
            ? MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Text(
                  l10n.guideTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text(l10n.guideTitle),
      ),
      body: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsetsDirectional.all(20),
            children: [
              SectionCard(
                title: l10n.guideDiagramTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.guideDiagramSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DiagramLegend(l10n: l10n),
                    const SizedBox(height: 16),
                    MermaidFlowchartView(
                      assetPath: diagramAsset,
                      onNodeTap: (nodeId) => _openNodeSection(context, nodeId),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: l10n.guideChartTitle,
                child: const PriceBreakdownChart(),
              ),
              const SizedBox(height: 16),
              SectionCard(
                title: l10n.guideWorkflowHeading,
                child: Column(
                  children: [
                    _AreaTile(
                      icon: Icons.menu_book_outlined,
                      tone: p.accent,
                      title: l10n.guideStep1Title,
                      body: l10n.guideStep1Body,
                    ),
                    const Divider(height: 24),
                    _AreaTile(
                      icon: Icons.auto_awesome_outlined,
                      tone: p.accent,
                      title: l10n.guideAreaAiTitle,
                      body: l10n.guideAreaAiBody,
                    ),
                    const Divider(height: 24),
                    _AreaTile(
                      icon: Icons.kitchen_outlined,
                      tone: p.ink,
                      title: l10n.guideStep3Title,
                      body: l10n.guideStep3Body,
                    ),
                    const Divider(height: 24),
                    _AreaTile(
                      icon: Icons.shopping_bag_outlined,
                      tone: p.warning,
                      title: l10n.guideStep4Title,
                      body: l10n.guideStep4Body,
                    ),
                    const Divider(height: 24),
                    _AreaTile(
                      icon: Icons.sell_outlined,
                      tone: p.positive,
                      title: l10n.guideStep2Title,
                      body: l10n.guideStep2Body,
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
                      spec: ScandaglioFormulas.paidUnitSymbolic(l10n),
                      example: l10n.guideFormulaPaidUnitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaUsableUnitTitle,
                      spec: ScandaglioFormulas.usableUnitSymbolic(l10n),
                      example: l10n.guideFormulaUsableUnitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaPlateCostTitle,
                      spec: ScandaglioFormulas.plateCostSymbolic(l10n),
                      example: l10n.guideFormulaPlateCostExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaSuggestPriceTitle,
                      spec: ScandaglioFormulas.suggestPriceSymbolic(l10n),
                      example: l10n.guideFormulaSuggestPriceExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaProfitTitle,
                      spec: ScandaglioFormulas.analyzeSymbolic(l10n),
                      example: l10n.guideFormulaProfitExample,
                    ),
                    const SizedBox(height: 12),
                    _FormulaBlock(
                      title: l10n.guideFormulaStockTitle,
                      spec: ScandaglioFormulas.stockSymbolic(l10n),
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

  void _openNodeSection(BuildContext context, String nodeId) {
    final route = switch (nodeId) {
      'ingredients' => '/ingredients',
      'purchases' => '/purchases',
      'ai' || 'recipes' || 'pricing' || 'stock' => '/recipes',
      _ => null,
    };
    if (route != null) {
      context.go(route);
    }
  }
}

class _DiagramLegend extends StatelessWidget {
  const _DiagramLegend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _LegendChip(
          icon: Icons.swap_vert_rounded,
          label: l10n.guideDiagramLegendBidirectional,
          color: p.accent,
          background: p.accentSoft.withValues(alpha: 0.45),
          borderColor: p.accent.withValues(alpha: 0.35),
        ),
        _LegendChip(
          icon: Icons.more_horiz_rounded,
          label: l10n.guideDiagramLegendOptional,
          color: p.inkMuted,
          background: p.surfaceSubtle,
          borderColor: p.border,
        ),
        _LegendChip(
          icon: Icons.arrow_outward_rounded,
          label: l10n.guideDiagramLegendInteractive,
          color: p.inkMuted,
          background: p.surfaceSubtle,
          borderColor: p.border,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: borderColor),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AreaTile extends StatelessWidget {
  const _AreaTile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: AlignmentDirectional.center,
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: p.border),
          ),
          child: Icon(icon, size: 18, color: tone),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(color: p.inkMuted),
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
    required this.spec,
    required this.example,
  });

  final String title;
  final FormulaSpec spec;
  final String example;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final exampleBase =
        theme.textTheme.bodySmall?.copyWith(
          color: p.inkMuted,
          fontFeatures: const [FontFeature.tabularFigures()],
        ) ??
        TextStyle(fontSize: 12.5, color: p.inkMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        MathFormulaBlock(
          equations: spec.equations,
          legendItems: spec.legend,
          showHeader: false,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 7,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: p.border),
              ),
              child: Text(
                l10n.guideExampleLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: p.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(top: 1),
                child: Text.rich(
                  TextSpan(
                    children: FormulaCaption.parseFormulaSpans(
                      example,
                      baseStyle: exampleBase,
                      boldColor: p.ink,
                      operatorColor: p.accent,
                      highlightOperators: false,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Divider(color: p.border),
      ],
    );
  }
}
