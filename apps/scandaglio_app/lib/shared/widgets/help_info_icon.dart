import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';

/// Accessible question-mark icon that pops up a styled multi-line explanation
/// on both mouse hover (desktop) and tap/click (mobile & desktop).
class HelpInfoIcon extends StatefulWidget {
  const HelpInfoIcon({
    required this.title,
    required this.body,
    required this.semanticLabel,
    this.compact = false,
    super.key,
  });

  final String title;
  final String body;
  final String semanticLabel;
  final bool compact;

  @override
  State<HelpInfoIcon> createState() => _HelpInfoIconState();
}

class _HelpInfoIconState extends State<HelpInfoIcon> {
  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final iconSize = widget.compact ? 14.0 : 20.0;
    final boxWidth = widget.compact ? 18.0 : 44.0;
    final boxHeight = widget.compact ? 14.0 : 44.0;
    final splashRadius = widget.compact ? 14.0 : 22.0;

    return Tooltip(
      key: _tooltipKey,
      waitDuration: const Duration(milliseconds: 200),
      showDuration: const Duration(seconds: 8),
      exitDuration: const Duration(milliseconds: 150),
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: false,
      excludeFromSemantics: true,
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsetsDirectional.all(12),
      margin: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      richMessage: TextSpan(
        children: [
          TextSpan(
            text: '${widget.title}\n',
            style: theme.textTheme.labelLarge?.copyWith(
              color: p.ink,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          TextSpan(
            text: widget.body,
            style: theme.textTheme.bodySmall?.copyWith(
              color: p.inkMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
      child: Semantics(
        button: true,
        label: widget.semanticLabel,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Material(
            type: MaterialType.transparency,
            child: InkResponse(
              onTap: () => _tooltipKey.currentState?.ensureTooltipVisible(),
              radius: splashRadius,
              child: SizedBox(
                width: boxWidth,
                height: boxHeight,
                child: Center(
                  child: Icon(
                    Icons.help_outline_rounded,
                    size: iconSize,
                    color: _hovered ? p.accent : p.inkMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
