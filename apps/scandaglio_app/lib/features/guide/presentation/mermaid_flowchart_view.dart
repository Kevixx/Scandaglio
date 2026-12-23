import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/app/app_theme.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_parser.dart';

/// Loads a localized Mermaid `.mmd` asset and renders its flowchart natively
/// with crisp themed cards, directional arrows, and edge-label pills.
class MermaidFlowchartView extends StatefulWidget {
  const MermaidFlowchartView({
    required this.assetPath,
    this.showSource = false,
    super.key,
  });

  final String assetPath;
  final bool showSource;

  @override
  State<MermaidFlowchartView> createState() => _MermaidFlowchartViewState();
}

class _MermaidFlowchartViewState extends State<MermaidFlowchartView> {
  late Future<String> _sourceFuture;

  @override
  void initState() {
    super.initState();
    _sourceFuture = rootBundle.loadString(widget.assetPath);
  }

  @override
  void didUpdateWidget(covariant MermaidFlowchartView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _sourceFuture = rootBundle.loadString(widget.assetPath);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: _sourceFuture,
    builder: (context, snapshot) {
      final source = snapshot.data;
      if (source == null) {
        return const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final chart = const MermaidFlowchartParser().parse(source);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FlowchartCanvas(chart: chart),
          if (widget.showSource) ...[
            const SizedBox(height: 14),
            _MermaidSourceBox(source: source),
          ],
        ],
      );
    },
  );
}

class _FlowchartCanvas extends StatelessWidget {
  const _FlowchartCanvas({required this.chart});

  final MermaidFlowchart chart;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        for (var i = 0; i < chart.layers.length; i++) ...[
          _LayerRow(
            nodeIds: chart.layers[i],
            nodes: chart.nodes,
          ),
          if (i < chart.layers.length - 1)
            _LayerConnector(
              fromIds: chart.layers[i],
              toIds: chart.layers[i + 1],
              edges: [
                for (final edge in chart.edges)
                  if (chart.layers[i].contains(edge.from) &&
                      chart.layers[i + 1].contains(edge.to))
                    edge,
              ],
              lineColor: p.border,
              arrowColor: p.accent,
            ),
        ],
      ],
    );
  }
}

class _LayerRow extends StatelessWidget {
  const _LayerRow({required this.nodeIds, required this.nodes});

  final List<String> nodeIds;
  final Map<String, MermaidNode> nodes;

  @override
  Widget build(BuildContext context) {
    if (nodeIds.length == 1) {
      final node = nodes[nodeIds.single];
      if (node == null) return const SizedBox.shrink();
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: _MermaidNodeCard(node: node),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < nodeIds.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: _MermaidNodeCard(
              node: nodes[nodeIds[i]]!, // Layer ids come from parsed nodes.
            ),
          ),
        ],
      ],
    );
  }
}

class _MermaidNodeCard extends StatelessWidget {
  const _MermaidNodeCard({required this.node});

  final MermaidNode node;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final (icon, toneColor, highlighted) = _styleFor(node.id, p);

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? p.accentSoft.withValues(alpha: 0.45)
            : p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.45) : p.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: AlignmentDirectional.center,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: p.border),
            ),
            child: Icon(icon, size: 18, color: toneColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(node.title, style: theme.textTheme.titleSmall),
                if (node.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(node.subtitle, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  (IconData, Color, bool) _styleFor(String id, AppPalette p) => switch (id) {
    'purchases' => (Icons.shopping_bag_outlined, p.accent, true),
    'ingredients' => (Icons.kitchen_outlined, p.ink, false),
    'recipes' => (Icons.menu_book_outlined, p.accent, true),
    'pricing' => (Icons.sell_outlined, p.positive, false),
    'stock' => (Icons.inventory_2_outlined, p.warning, false),
    _ => (Icons.circle_outlined, p.inkMuted, false),
  };
}

class _LayerConnector extends StatelessWidget {
  const _LayerConnector({
    required this.fromIds,
    required this.toIds,
    required this.edges,
    required this.lineColor,
    required this.arrowColor,
  });

  final List<String> fromIds;
  final List<String> toIds;
  final List<MermaidEdge> edges;
  final Color lineColor;
  final Color arrowColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final isSingleDown = fromIds.length == 1 && toIds.length == 1;

    if (isSingleDown) {
      final label = edges.isEmpty ? '' : edges.first.label;
      return SizedBox(
        height: label.isEmpty ? 32 : 52,
        width: double.infinity,
        child: Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _VerticalArrowPainter(
                  color: lineColor,
                  head: arrowColor,
                ),
              ),
            ),
            if (label.isNotEmpty) _EdgeLabelPill(label: label, palette: p),
          ],
        ),
      );
    }

    // Fan-out connector (1 → N) with per-branch label pills.
    return Column(
      children: [
        SizedBox(
          height: 30,
          width: double.infinity,
          child: CustomPaint(
            painter: _FanOutPainter(
              branchCount: toIds.length,
              color: lineColor,
              head: arrowColor,
            ),
          ),
        ),
        if (edges.any((e) => e.label.isNotEmpty))
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Row(
              children: [
                for (var i = 0; i < toIds.length; i++) ...[
                  if (i > 0) const SizedBox(width: 14),
                  Expanded(
                    child: Center(
                      child: _EdgeLabelPill(
                        label:
                            edges
                                .where((e) => e.to == toIds[i])
                                .map((e) => e.label)
                                .firstOrNull ??
                            '',
                        palette: p,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _EdgeLabelPill extends StatelessWidget {
  const _EdgeLabelPill({required this.label, required this.palette});

  final String label;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: palette.inkMuted,
        ),
      ),
    );
  }
}

class _MermaidSourceBox extends StatelessWidget {
  const _MermaidSourceBox({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(
          source.trim(),
          style: TextStyle(
            fontFamily: AppTheme.monoFont,
            fontSize: 12,
            height: 1.5,
            color: p.inkMuted,
          ),
        ),
      ),
    );
  }
}

final class _VerticalArrowPainter extends CustomPainter {
  const _VerticalArrowPainter({required this.color, required this.head});

  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height - 5), paint);
    _drawArrowHead(canvas, Offset(x, size.height - 1), head);
  }

  @override
  bool shouldRepaint(covariant _VerticalArrowPainter old) =>
      old.color != color || old.head != head;
}

final class _FanOutPainter extends CustomPainter {
  const _FanOutPainter({
    required this.branchCount,
    required this.color,
    required this.head,
  });

  final int branchCount;
  final Color color;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    if (branchCount <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final midX = size.width / 2;
    final midY = size.height * 0.48;
    final xs = [
      for (var i = 0; i < branchCount; i++)
        size.width * ((i + 0.5) / branchCount),
    ];

    final path = Path()
      ..moveTo(midX, 0)
      ..lineTo(midX, midY)
      ..moveTo(xs.first, midY)
      ..lineTo(xs.last, midY);
    for (final x in xs) {
      path
        ..moveTo(x, midY)
        ..lineTo(x, size.height - 5);
    }
    canvas.drawPath(path, paint);
    for (final x in xs) {
      _drawArrowHead(canvas, Offset(x, size.height - 1), head);
    }
  }

  @override
  bool shouldRepaint(covariant _FanOutPainter old) =>
      old.branchCount != branchCount || old.color != color || old.head != head;
}

void _drawArrowHead(Canvas canvas, Offset tip, Color color) {
  final arrow = Path()
    ..moveTo(tip.dx, tip.dy)
    ..lineTo(tip.dx - 4.5, tip.dy - 6)
    ..lineTo(tip.dx + 4.5, tip.dy - 6)
    ..close();
  canvas.drawPath(arrow, Paint()..color = color);
}
