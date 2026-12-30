import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/widgets/editor_action_row.dart';

/// Opens a themed calendar date picker dialog with generous bottom and side
/// margins around its Cancel and OK action buttons.
Future<DateTime?> showScandaglioDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) => showDialog<DateTime>(
  context: context,
  builder: (dialogContext) => ScandaglioDatePickerDialog(
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  ),
);

/// Clean Material calendar dialog wrapping [CalendarDatePicker] with consistent
/// Scandaglio spacing around the Cancel and OK buttons.
class ScandaglioDatePickerDialog extends StatefulWidget {
  const ScandaglioDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    super.key,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<ScandaglioDatePickerDialog> createState() =>
      _ScandaglioDatePickerDialogState();
}

class _ScandaglioDatePickerDialogState
    extends State<ScandaglioDatePickerDialog> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = DateUtils.dateOnly(widget.initialDate);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final materialL10n = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final theme = Theme.of(context);

    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      materialL10n.datePickerHelpText,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: p.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormatter(locale).formatDate(_selected),
                      style: theme.textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.border),
              CalendarDatePicker(
                initialDate: _selected,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                onDateChanged: (date) =>
                    setState(() => _selected = DateUtils.dateOnly(date)),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 16),
                child: EditorActionRow(
                  cancelAction: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  trailingActions: [
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(_selected),
                      child: Text(materialL10n.okButtonLabel),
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
