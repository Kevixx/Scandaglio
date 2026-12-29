import 'package:material_ui/material_ui.dart';

/// Footer action bar that anchors [cancelAction] on the leading (left) edge
/// and aligns all remaining [trailingActions] to the trailing (right) edge.
class EditorActionRow extends StatelessWidget {
  const EditorActionRow({
    required this.cancelAction,
    required this.trailingActions,
    super.key,
  });

  final Widget cancelAction;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context) => Row(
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
