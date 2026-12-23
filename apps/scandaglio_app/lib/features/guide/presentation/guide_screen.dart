import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_view.dart';
import 'package:scandaglio_app/features/guide/presentation/price_breakdown_chart.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/widgets/formula_caption.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';

/// Dedicated "How it works" & Formulas reference screen with a Mermaid (`.mmd`)
/// workflow diagram, price breakdown chart, step explanations, and formulas.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  bool _showMermaidSource = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final lang = Localizations.localeOf(context).languageCode;
    final diagramAsset = lang == 'it'
        ? 'assets/diagrams/workflow_it.mmd'
        : 'assets/diagrams/workflow_en.mmd';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.guideTitle)),
      body: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsetsDirectional.all(20),
            children: [
              SectionCard(
                title: l10n.guideDiagramTitle,
                trailing: TextButton.icon(
                  onPressed: () =>
                      setState(() => _showMermaidSource = !_showMermaidSource),
                  icon: Icon(
                    _showMermaidSource ? Icons.code_off : Icons.code_rounded,
                    size: 16,
                  ),
                  label: Text(
                    _showMermaidSource
                        ? l10n.guideHideMermaidSource
                        : l10n.guideShowMermaidSource,
                  ),
                ),
                child: MermaidFlowchartView(
                  assetPath: diagramAsset,
                  showSource: _showMermaidSource,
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
                    _StepTile(
                      step: '1',
                      title: l10n.guideStep1Title,
                      body: l10n.guideStep1Body,
                    ),
                    const Divider(height: 24),
                    _StepTile(
                      step: '2',
                      title: l10n.guideStep2Title,
                      body: l10n.guideStep2Body,
                    ),
                    const Divider(height: 24),
                    _StepTile(
                      step: '3',
                      title: l10n.guideStep3Title,
                      body: l10n.guideStep3Body,
                    ),
                    const Divider(height: 24),
                    _StepTile(
                      step: '4',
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
    required this.step,
    required this.title,
    required this.body,
  });

  final String step;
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
          width: 30,
          height: 30,
          alignment: AlignmentDirectional.center,
          decoration: BoxDecoration(
            color: p.accentSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            step,
            style: TextStyle(fontWeight: FontWeight.w700, color: p.accent),
          ),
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
    required this.expression,
    required this.example,
  });

  final String title;
  final String expression;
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
        FormulaCaption(text: expression, showHeader: false),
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
