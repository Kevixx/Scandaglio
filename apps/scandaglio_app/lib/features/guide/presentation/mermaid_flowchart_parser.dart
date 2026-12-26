import 'package:meta/meta.dart';

/// Parsed node from a Mermaid `flowchart` (`.mmd`) definition.
@immutable
final class MermaidNode {
  const MermaidNode({
    required this.id,
    required this.title,
    this.subtitle = '',
  });

  final String id;
  final String title;
  final String subtitle;
}

/// Parsed directed or bidirectional edge from a Mermaid `flowchart` (`.mmd`)
/// definition.
@immutable
final class MermaidEdge {
  const MermaidEdge({
    required this.from,
    required this.to,
    this.label = '',
    this.bidirectional = false,
    this.dashed = false,
  });

  final String from;
  final String to;
  final String label;
  final bool bidirectional;
  final bool dashed;
}

/// Directed acyclic flowchart parsed from a `.mmd` source string, arranged
/// into top-to-bottom layers.
@immutable
final class MermaidFlowchart {
  MermaidFlowchart({
    required Map<String, MermaidNode> nodes,
    required List<MermaidEdge> edges,
    required List<List<String>> layers,
  }) : nodes = Map.unmodifiable(nodes),
       edges = List.unmodifiable(edges),
       layers = List.unmodifiable([
         for (final layer in layers) List<String>.unmodifiable(layer),
       ]);

  final Map<String, MermaidNode> nodes;
  final List<MermaidEdge> edges;
  final List<List<String>> layers;
}

/// Parses standard Mermaid `flowchart TD` `.mmd` definitions into a layered
/// [MermaidFlowchart] graph for native Flutter rendering.
final class MermaidFlowchartParser {
  const MermaidFlowchartParser();

  static final RegExp _nodePattern = RegExp(
    r'^\s*([A-Za-z0-9_-]+)\s*\["?([^"\]]+)"?\]\s*$',
  );
  static final RegExp _edgePattern = RegExp(
    r'^\s*([A-Za-z0-9_-]+)\s*(<-->|<-\.->|-\.->|-->)\s*(?:\|"([^"]*)"\|)?\s*([A-Za-z0-9_-]+)\s*$',
  );

  MermaidFlowchart parse(String source) {
    final nodes = <String, MermaidNode>{};
    final edges = <MermaidEdge>[];

    for (final rawLine in source.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty ||
          line.startsWith('%%') ||
          line.startsWith('flowchart ') ||
          line.startsWith('graph ')) {
        continue;
      }
      final edgeMatch = _edgePattern.firstMatch(line);
      if (edgeMatch != null) {
        final from = edgeMatch.group(1)!; // Group 1 always matches in regex.
        final arrow = edgeMatch.group(2)!; // Group 2 always matches in regex.
        final label = edgeMatch.group(3)?.trim() ?? '';
        final to = edgeMatch.group(4)!; // Group 4 always matches in regex.
        nodes
          ..putIfAbsent(from, () => MermaidNode(id: from, title: from))
          ..putIfAbsent(to, () => MermaidNode(id: to, title: to));
        edges.add(
          MermaidEdge(
            from: from,
            to: to,
            label: label,
            bidirectional: arrow.startsWith('<'),
            dashed: arrow.contains('.'),
          ),
        );
        continue;
      }
      final nodeMatch = _nodePattern.firstMatch(line);
      if (nodeMatch != null) {
        final id = nodeMatch.group(1)!; // Group 1 always matches in regex.
        final content = nodeMatch.group(2)!; // Group 2 always matches in regex.
        final parts = content.split(RegExp('<br/?>', caseSensitive: false));
        nodes[id] = MermaidNode(
          id: id,
          title: parts.first.trim(),
          subtitle: parts.length > 1 ? parts.sublist(1).join(' ').trim() : '',
        );
      }
    }

    final layers = _computeLayers(nodes.keys.toList(), edges);
    return MermaidFlowchart(nodes: nodes, edges: edges, layers: layers);
  }

  List<List<String>> _computeLayers(
    List<String> nodeOrder,
    List<MermaidEdge> edges,
  ) {
    final rank = <String, int>{for (final id in nodeOrder) id: 0};
    // Longest-path layering bounded by node count to avoid cycles hanging.
    for (var pass = 0; pass < nodeOrder.length; pass++) {
      var changed = false;
      for (final edge in edges) {
        final candidate = (rank[edge.from] ?? 0) + 1;
        if (candidate > (rank[edge.to] ?? 0)) {
          rank[edge.to] = candidate;
          changed = true;
        }
      }
      if (!changed) break;
    }

    final maxRank = rank.values.fold(0, (a, b) => a > b ? a : b);
    return [
      for (var r = 0; r <= maxRank; r++)
        [
          for (final id in nodeOrder)
            if (rank[id] == r) id,
        ],
    ].where((layer) => layer.isNotEmpty).toList();
  }
}
