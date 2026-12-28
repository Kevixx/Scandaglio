import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_compact_rail_painters.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_painters.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_parser.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_node_card.dart';

const double _kColumnGap = 14;

/// Loads a localized Mermaid `.mmd` asset and renders its flowchart natively
/// with crisp themed cards, fan-in/fan-out connectors, bidirectional arrows,
/// and responsive phone/desktop layout.
class MermaidFlowchartView extends StatefulWidget {
  const MermaidFlowchartView({
    required this.assetPath,
    this.onNodeTap,
    super.key,
  });

  final String assetPath;

  /// Optional callback invoked with a node's Mermaid id when tapped.
  final ValueChanged<String>? onNodeTap;

  @override
  State<MermaidFlowchartView> createState() => _MermaidFlowchartViewState();
}

class _MermaidFlowchartViewState extends State<MermaidFlowchartView> {
  MermaidFlowchart? _chart;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  @override
  void didUpdateWidget(covariant MermaidFlowchartView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _chart = null;
      _loadChart();
    }
  }

  void _loadChart() {
    var syncComplete = false;
    final assetPath = widget.assetPath;
    unawaited(
      rootBundle
          .loadStructuredData<MermaidFlowchart>(
            assetPath,
            (source) =>
                SynchronousFuture(const MermaidFlowchartParser().parse(source)),
          )
          .then((chart) {
            if (!mounted || widget.assetPath != assetPath) return;
            if (syncComplete) {
              setState(() => _chart = chart);
            } else {
              _chart = chart;
            }
          }),
    );
    syncComplete = true;
  }

  @override
  Widget build(BuildContext context) {
    final chart = _chart;
    if (chart == null) {
      return const SizedBox(height: 160);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final maxCols = chart.layers.fold(
          1,
          (best, layer) => layer.length > best ? layer.length : best,
        );
        final minWideWidth = maxCols >= 3 ? 560.0 : 420.0;
        final useCompact =
            constraints.maxWidth < minWideWidth ||
            (textScale >= 1.35 && constraints.maxWidth < minWideWidth + 140);
        return useCompact
            ? _CompactFlowchartCanvas(chart: chart, onNodeTap: widget.onNodeTap)
            : _WideFlowchartCanvas(chart: chart, onNodeTap: widget.onNodeTap);
      },
    );
  }
}

class _WideFlowchartCanvas extends StatelessWidget {
  const _WideFlowchartCanvas({required this.chart, required this.onNodeTap});

  final MermaidFlowchart chart;
  final ValueChanged<String>? onNodeTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        for (var i = 0; i < chart.layers.length; i++) ...[
          _WideLayerRow(
            nodeIds: chart.layers[i],
            nodes: chart.nodes,
            onNodeTap: onNodeTap,
          ),
          if (i < chart.layers.length - 1)
            _WideLayerConnector(
              fromIds: chart.layers[i],
              toIds: chart.layers[i + 1],
              edges: _edgesBetween(chart, i, i + 1),
              lineColor: p.border,
              arrowColor: p.accent,
            ),
        ],
      ],
    );
  }
}

class _CompactFlowchartCanvas extends StatelessWidget {
  const _CompactFlowchartCanvas({
    required this.chart,
    required this.onNodeTap,
  });

  final MermaidFlowchart chart;
  final ValueChanged<String>? onNodeTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < chart.layers.length; i++) ...[
          _CompactLayerGroup(
            chart: chart,
            layerIndex: i,
            onNodeTap: onNodeTap,
          ),
          if (i < chart.layers.length - 1)
            _CompactBridgeConnector(
              fromCount: chart.layers[i].length,
              toCount: chart.layers[i + 1].length,
              edges: _edgesBetween(chart, i, i + 1),
              lineColor: p.border,
              arrowColor: p.accent,
            ),
        ],
      ],
    );
  }
}

class _CompactLayerGroup extends StatelessWidget {
  const _CompactLayerGroup({
    required this.chart,
    required this.layerIndex,
    required this.onNodeTap,
  });

  final MermaidFlowchart chart;
  final int layerIndex;
  final ValueChanged<String>? onNodeTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final textDirection = Directionality.of(context);
    final nodeIds = chart.layers[layerIndex];
    if (nodeIds.length == 1) {
      final node = chart.nodes[nodeIds.single];
      if (node == null) return const SizedBox.shrink();
      return MermaidNodeCard(node: node, onTap: _tapFor(node.id));
    }

    final incomingEdges = layerIndex > 0
        ? _edgesBetween(chart, layerIndex - 1, layerIndex)
        : const <MermaidEdge>[];
    final outgoingEdges = layerIndex < chart.layers.length - 1
        ? _edgesBetween(chart, layerIndex, layerIndex + 1)
        : const <MermaidEdge>[];
    final isFanIn = outgoingEdges.isNotEmpty && incomingEdges.isEmpty;
    final matched = [
      for (final id in nodeIds)
        if (isFanIn)
          outgoingEdges.where((e) => e.from == id).firstOrNull
        else
          incomingEdges.where((e) => e.to == id).firstOrNull,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < nodeIds.length; i++)
          _buildRailRow(
            index: i,
            count: nodeIds.length,
            nodeId: nodeIds[i],
            matched: matched,
            incoming: incomingEdges
                .where((e) => e.to == nodeIds[i])
                .firstOrNull,
            outgoing: outgoingEdges
                .where((e) => e.from == nodeIds[i])
                .firstOrNull,
            isFanIn: isFanIn,
            palette: p,
            textDirection: textDirection,
          ),
      ],
    );
  }

  Widget _buildRailRow({
    required int index,
    required int count,
    required String nodeId,
    required List<MermaidEdge?> matched,
    required MermaidEdge? incoming,
    required MermaidEdge? outgoing,
    required bool isFanIn,
    required AppPalette palette,
    required TextDirection textDirection,
  }) {
    final bottomGap = index < count - 1 ? 10.0 : 0.0;
    final edge = matched[index];
    final armBidi = edge?.bidirectional ?? false;
    final armDashed = edge?.dashed ?? false;

    final bool hasTopTrunk;
    final bool topBidi;
    final bool topDashed;
    final bool hasBottomTrunk;
    final bool bottomBidi;
    final bool bottomDashed;
    final bool armPointsIntoCard;

    if (isFanIn) {
      hasTopTrunk = index > 0;
      topBidi = _anyBidi(matched, 0, index);
      topDashed = _allDashed(matched, 0, index);
      hasBottomTrunk = true;
      bottomBidi = _anyBidi(matched, 0, index + 1);
      bottomDashed = _allDashed(matched, 0, index + 1);
      armPointsIntoCard = armBidi;
    } else {
      hasTopTrunk = true;
      topBidi = _anyBidi(matched, index, count);
      topDashed = _allDashed(matched, index, count);
      hasBottomTrunk = index < count - 1;
      bottomBidi = _anyBidi(matched, index + 1, count);
      bottomDashed = _allDashed(matched, index + 1, count);
      armPointsIntoCard = true;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: kCompactRailWidth,
            child: CustomPaint(
              painter: CompactRailBranchPainter(
                hasTopTrunk: hasTopTrunk,
                topTrunkBidirectional: topBidi,
                topTrunkDashed: topDashed,
                hasBottomTrunk: hasBottomTrunk,
                bottomTrunkBidirectional: bottomBidi,
                bottomTrunkDashed: bottomDashed,
                armBidirectional: armBidi,
                armDashed: armDashed,
                armPointsIntoCard: armPointsIntoCard,
                bottomGap: bottomGap,
                color: palette.border,
                head: palette.accent,
                textDirection: textDirection,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(bottom: bottomGap),
              child: MermaidNodeCard(
                node: chart.nodes[nodeId]!, // Layer ids come from parsed nodes.
                onTap: _tapFor(nodeId),
                topEdge: incoming,
                bottomEdge: outgoing,
                palette: palette,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static bool _anyBidi(List<MermaidEdge?> edges, int start, int end) {
    for (var i = start; i < end; i++) {
      if (edges[i]?.bidirectional ?? false) return true;
    }
    return false;
  }

  static bool _allDashed(List<MermaidEdge?> edges, int start, int end) {
    var hasAny = false;
    for (var i = start; i < end; i++) {
      final edge = edges[i];
      if (edge == null) continue;
      hasAny = true;
      if (!edge.dashed) return false;
    }
    return hasAny;
  }

  VoidCallback? _tapFor(String id) {
    final callback = onNodeTap;
    return callback == null ? null : () => callback(id);
  }
}

class _CompactBridgeConnector extends StatelessWidget {
  const _CompactBridgeConnector({
    required this.fromCount,
    required this.toCount,
    required this.edges,
    required this.lineColor,
    required this.arrowColor,
  });

  final int fromCount;
  final int toCount;
  final List<MermaidEdge> edges;
  final Color lineColor;
  final Color arrowColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final anyBidi = edges.any((e) => e.bidirectional);
    final allDashed = edges.isNotEmpty && edges.every((e) => e.dashed);

    // 1 -> 1 centered vertical arrow with optional pill label.
    if (fromCount == 1 && toCount == 1) {
      final label = edges.isNotEmpty ? edges.first.label : '';
      return SizedBox(
        height: label.isEmpty ? 30 : 50,
        width: double.infinity,
        child: Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: VerticalArrowPainter(
                  color: lineColor,
                  head: arrowColor,
                  bidirectional: anyBidi,
                  dashed: allDashed,
                ),
              ),
            ),
            if (label.isNotEmpty)
              FlowchartEdgeLabelPill(
                label: label,
                palette: p,
                bidirectional: anyBidi,
                dashed: allDashed,
              ),
          ],
        ),
      );
    }

    // Rail-aligned stem connecting the multi-card tree spine into or out of
    // the full-width hub card.
    final isFanInBridge = fromCount > 1 && toCount == 1;
    return SizedBox(
      height: 18,
      width: double.infinity,
      child: CustomPaint(
        painter: CompactRailBridgePainter(
          color: lineColor,
          head: arrowColor,
          arrowDown: isFanInBridge,
          arrowUp: !isFanInBridge && anyBidi,
          dashed: allDashed,
          bidirectional: anyBidi,
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _WideLayerRow extends StatelessWidget {
  const _WideLayerRow({
    required this.nodeIds,
    required this.nodes,
    required this.onNodeTap,
  });

  final List<String> nodeIds;
  final Map<String, MermaidNode> nodes;
  final ValueChanged<String>? onNodeTap;

  @override
  Widget build(BuildContext context) {
    final tap = onNodeTap;
    if (nodeIds.length == 1) {
      final node = nodes[nodeIds.single];
      if (node == null) return const SizedBox.shrink();
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: MermaidNodeCard(
          node: node,
          onTap: tap == null ? null : () => tap(node.id),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < nodeIds.length; i++) ...[
            if (i > 0) const SizedBox(width: _kColumnGap),
            Expanded(
              child: MermaidNodeCard(
                node: nodes[nodeIds[i]]!, // Layer ids come from parsed nodes.
                onTap: tap == null ? null : () => tap(nodeIds[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WideLayerConnector extends StatelessWidget {
  const _WideLayerConnector({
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

    // 1 -> 1 vertical connector.
    if (fromIds.length == 1 && toIds.length == 1) {
      final edge = edges.firstOrNull;
      final label = edge?.label ?? '';
      return SizedBox(
        height: label.isEmpty ? 32 : 52,
        width: double.infinity,
        child: Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: VerticalArrowPainter(
                  color: lineColor,
                  head: arrowColor,
                  bidirectional: edge?.bidirectional ?? false,
                  dashed: edge?.dashed ?? false,
                ),
              ),
            ),
            if (label.isNotEmpty)
              FlowchartEdgeLabelPill(
                label: label,
                palette: p,
                bidirectional: edge?.bidirectional ?? false,
                dashed: edge?.dashed ?? false,
              ),
          ],
        ),
      );
    }

    // N -> 1 fan-in connector (multiple entry points converging into a hub).
    if (fromIds.length > 1 && toIds.length == 1) {
      final matched = [
        for (final id in fromIds) edges.where((e) => e.from == id).firstOrNull,
      ];
      final styles = _branchStyles(matched);
      return Column(
        children: [
          SizedBox(
            height: 16,
            width: double.infinity,
            child: CustomPaint(
              painter: FanInTopStemsPainter(
                branches: styles,
                gap: _kColumnGap,
                color: lineColor,
                head: arrowColor,
              ),
            ),
          ),
          if (matched.any((e) => (e?.label ?? '').isNotEmpty))
            _BranchPillRow(matchedEdges: matched, palette: p),
          SizedBox(
            height: 28,
            width: double.infinity,
            child: CustomPaint(
              painter: FanInCollectorPainter(
                branches: styles,
                gap: _kColumnGap,
                color: lineColor,
                head: arrowColor,
              ),
            ),
          ),
        ],
      );
    }

    // 1 -> N (or fallback) fan-out connector with per-branch label pills.
    final matched = [
      for (final id in toIds) edges.where((e) => e.to == id).firstOrNull,
    ];
    final styles = _branchStyles(matched);
    return Column(
      children: [
        SizedBox(
          height: 28,
          width: double.infinity,
          child: CustomPaint(
            painter: FanOutDistributorPainter(
              branches: styles,
              gap: _kColumnGap,
              color: lineColor,
              head: arrowColor,
            ),
          ),
        ),
        if (matched.any((e) => (e?.label ?? '').isNotEmpty))
          _BranchPillRow(matchedEdges: matched, palette: p),
        SizedBox(
          height: 16,
          width: double.infinity,
          child: CustomPaint(
            painter: FanOutBottomTipsPainter(
              branches: styles,
              gap: _kColumnGap,
              color: lineColor,
              head: arrowColor,
            ),
          ),
        ),
      ],
    );
  }

  List<FlowchartBranchStyle> _branchStyles(List<MermaidEdge?> matched) => [
    for (final e in matched)
      FlowchartBranchStyle(
        bidirectional: e?.bidirectional ?? false,
        dashed: e?.dashed ?? false,
      ),
  ];
}

class _BranchPillRow extends StatelessWidget {
  const _BranchPillRow({required this.matchedEdges, required this.palette});

  final List<MermaidEdge?> matchedEdges;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < matchedEdges.length; i++) ...[
        if (i > 0) const SizedBox(width: _kColumnGap),
        Expanded(
          child: Center(
            child: FlowchartEdgeLabelPill(
              label: matchedEdges[i]?.label ?? '',
              palette: palette,
              bidirectional: matchedEdges[i]?.bidirectional ?? false,
              dashed: matchedEdges[i]?.dashed ?? false,
            ),
          ),
        ),
      ],
    ],
  );
}

List<MermaidEdge> _edgesBetween(
  MermaidFlowchart chart,
  int fromLayer,
  int toLayer,
) => [
  for (final edge in chart.edges)
    if (chart.layers[fromLayer].contains(edge.from) &&
        chart.layers[toLayer].contains(edge.to))
      edge,
];
