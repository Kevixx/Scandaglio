import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/guide/presentation/mermaid_flowchart_parser.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';

/// Themed card representing a single node in `MermaidFlowchartView`, with
/// optional tap navigation and inline compact-mode edge tags.
class MermaidNodeCard extends StatelessWidget {
  const MermaidNodeCard({
    required this.node,
    this.onTap,
    this.topEdge,
    this.bottomEdge,
    this.palette,
    super.key,
  });

  final MermaidNode node;
  final VoidCallback? onTap;
  final MermaidEdge? topEdge;
  final MermaidEdge? bottomEdge;
  final AppPalette? palette;

  @override
  Widget build(BuildContext context) {
    final p = palette ?? AppPalette.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final (icon, toneColor, highlighted) = _styleFor(node.id, p);
    final radius = BorderRadius.circular(12);
    final incoming = topEdge;
    final outgoing = bottomEdge;

    final content = Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? p.accentSoft.withValues(alpha: 0.5)
            : p.surfaceSubtle,
        borderRadius: radius,
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.5) : p.border,
          width: highlighted ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (incoming != null && incoming.label.isNotEmpty) ...[
            _CompactEdgeTag(edge: incoming, palette: p),
            const SizedBox(height: 8),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              if (onTap != null) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: highlighted ? p.accent : p.inkMuted,
                ),
              ],
            ],
          ),
          if (outgoing != null && outgoing.label.isNotEmpty) ...[
            const SizedBox(height: 10),
            _CompactEdgeTag(edge: outgoing, palette: p),
          ],
        ],
      ),
    );

    if (onTap == null) return content;

    final semanticsLabel =
        l10n?.guideDiagramOpenNodeSemantics(node.title) ?? node.title;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(borderRadius: radius, onTap: onTap, child: content),
      ),
    );
  }

  (IconData, Color, bool) _styleFor(String id, AppPalette p) => switch (id) {
    'ai' => (Icons.auto_awesome_outlined, p.accent, false),
    'purchases' => (Icons.shopping_bag_outlined, p.warning, false),
    'ingredients' => (Icons.kitchen_outlined, p.ink, false),
    'recipes' => (Icons.menu_book_outlined, p.accent, true),
    'pricing' => (Icons.sell_outlined, p.positive, false),
    'stock' => (Icons.inventory_2_outlined, p.warning, false),
    _ => (Icons.circle_outlined, p.inkMuted, false),
  };
}

/// Pill displaying an edge label between layers in the wide flowchart view.
class FlowchartEdgeLabelPill extends StatelessWidget {
  const FlowchartEdgeLabelPill({
    required this.label,
    required this.palette,
    this.bidirectional = false,
    this.dashed = false,
    super.key,
  });

  final String label;
  final AppPalette palette;
  final bool bidirectional;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    final borderColor = bidirectional
        ? palette.accent.withValues(alpha: 0.4)
        : palette.border;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bidirectional
            ? palette.accentSoft.withValues(alpha: 0.5)
            : palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: bidirectional ? palette.accent : palette.inkMuted,
          fontStyle: dashed ? FontStyle.italic : FontStyle.normal,
        ),
      ),
    );
  }
}

class _CompactEdgeTag extends StatelessWidget {
  const _CompactEdgeTag({required this.edge, required this.palette});

  final MermaidEdge edge;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final icon = edge.bidirectional
        ? Icons.swap_vert_rounded
        : Icons.south_rounded;
    final tint = edge.bidirectional ? palette.accent : palette.inkMuted;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: edge.bidirectional
              ? palette.accent.withValues(alpha: 0.35)
              : palette.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: tint),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              edge.label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: tint,
                fontStyle: edge.dashed ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
