import 'package:material_ui/material_ui.dart';

/// Footer action bar for inline editors:
/// - With 2 buttons ([cancelAction] + 1 trailing action), aligns both on the
///   trailing (right) edge.
/// - With 3+ buttons ([cancelAction] + 2+ trailing actions), anchors
///   [cancelAction] on the leading (left) edge and keeps the rest on the right.
class EditorActionRow extends StatelessWidget {
  const EditorActionRow({
    required this.cancelAction,
    required this.trailingActions,
    super.key,
  });

  final Widget cancelAction;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context) {
    if (trailingActions.length < 2) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [cancelAction, ...trailingActions],
      );
    }
    return Row(
      children: [
        cancelAction,
        const SizedBox(width: 8),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: trailingActions,
            ),
          ),
        ),
      ],
    );
  }
}
