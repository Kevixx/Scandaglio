import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/widgets/editor_action_row.dart';
import 'package:scandaglio_app/shared/widgets/help_info_icon.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Compact inline override panel for editing a recipe's Q-factor % directly
/// inside `CostingTab` (or resetting it to the workspace default).
class RecipeQFactorInlineEditor extends StatefulWidget {
  const RecipeQFactorInlineEditor({
    required this.recipeQFactor,
    required this.workspaceDefault,
    required this.onSave,
    required this.onClose,
    super.key,
  });

  final Percentage? recipeQFactor;
  final Percentage workspaceDefault;
  final Future<List<String>> Function(Percentage? qFactor) onSave;
  final VoidCallback onClose;

  @override
  State<RecipeQFactorInlineEditor> createState() =>
      _RecipeQFactorInlineEditorState();
}

class _RecipeQFactorInlineEditorState extends State<RecipeQFactorInlineEditor> {
  late final TextEditingController _controller;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.recipeQFactor;
    _controller = TextEditingController(
      text: initial == null
          ? ''
          : const PercentageFormatter('en').formatEditable(initial),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final defaultText = PercentageFormatter(
      locale,
    ).formatCompact(widget.workspaceDefault);

    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.accent.withValues(alpha: 0.45), width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.costingQFactorSubtitle(defaultText),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: 10),
            ValidationBanner(messages: _errors),
          ],
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _errors = const []),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.recipesQFactorLabel(defaultText),
              suffixIcon: HelpInfoIcon(
                title: l10n.helpQFactorTitle,
                body: l10n.helpQFactorBody,
                semanticLabel: l10n.helpQFactorTooltip,
              ),
            ),
          ),
          const SizedBox(height: 12),
          EditorActionRow(
            cancelAction: TextButton(
              onPressed: _saving ? null : widget.onClose,
              child: Text(l10n.commonCancel),
            ),
            trailingActions: [
              if (widget.recipeQFactor != null)
                OutlinedButton(
                  onPressed: _saving ? null : _resetToDefault,
                  child: Text(l10n.pricingRecipeTargetReset(defaultText)),
                ),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final raw = _controller.text.trim();
    Percentage? next;
    if (raw.isNotEmpty) {
      final parsed = const DecimalInputParser().tryParse(raw);
      if (parsed == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      next = Percentage.fromPercent(parsed);
    }
    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSave(next);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
    if (errors.isEmpty) widget.onClose();
  }

  Future<void> _resetToDefault() async {
    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSave(null);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
    if (errors.isEmpty) widget.onClose();
  }
}

/// Compact inline editor for changing the recipe's base portions yielded
/// directly inside the Scale recipe card.
class RecipeBasePortionsInlineEditor extends StatefulWidget {
  const RecipeBasePortionsInlineEditor({
    required this.initialPortions,
    required this.onSave,
    required this.onClose,
    super.key,
  });

  final Decimal initialPortions;
  final Future<List<String>> Function(Decimal portions) onSave;
  final VoidCallback onClose;

  @override
  State<RecipeBasePortionsInlineEditor> createState() =>
      _RecipeBasePortionsInlineEditorState();
}

class _RecipeBasePortionsInlineEditorState
    extends State<RecipeBasePortionsInlineEditor> {
  late final TextEditingController _controller;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialPortions.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);

    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errors.isNotEmpty) ...[
            ValidationBanner(messages: _errors),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _errors = const []),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: l10n.recipesPortionsLabel),
          ),
          const SizedBox(height: 10),
          EditorActionRow(
            cancelAction: TextButton(
              onPressed: _saving ? null : widget.onClose,
              child: Text(l10n.commonCancel),
            ),
            trailingActions: [
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(l10n.commonSave),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final parsed = const DecimalInputParser().tryParse(_controller.text);
    if (parsed == null) {
      setState(() => _errors = [l10n.validationInvalidNumber]);
      return;
    }
    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSave(parsed);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
    if (errors.isEmpty) widget.onClose();
  }
}

/// Calm inline Notes card at the bottom of `CostingTab` that switches into an
/// editable text box on tap.
class RecipeNotesCard extends StatefulWidget {
  const RecipeNotesCard({
    required this.notes,
    required this.onSave,
    super.key,
  });

  final String notes;
  final Future<List<String>> Function(String notes) onSave;

  @override
  State<RecipeNotesCard> createState() => _RecipeNotesCardState();
}

class _RecipeNotesCardState extends State<RecipeNotesCard> {
  late final TextEditingController _controller;
  bool _editing = false;
  bool _saving = false;
  List<String> _errors = const [];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.notes);
  }

  @override
  void didUpdateWidget(covariant RecipeNotesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.notes != widget.notes) {
      _controller.text = widget.notes;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final p = AppPalette.of(context);

    return SectionCard(
      title: l10n.costingNotesHeading,
      child: _editing
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errors.isNotEmpty) ...[
                  ValidationBanner(messages: _errors),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: _controller,
                  minLines: 2,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l10n.recipesNotesLabel,
                  ),
                ),
                const SizedBox(height: 12),
                EditorActionRow(
                  cancelAction: TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                            _controller.text = widget.notes;
                            _editing = false;
                            _errors = const [];
                          }),
                    child: Text(l10n.commonCancel),
                  ),
                  trailingActions: [
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(l10n.commonSave),
                    ),
                  ],
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _startEditing,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
                    child: Text(
                      widget.notes.trim().isEmpty
                          ? l10n.costingNotesEmptyHint
                          : widget.notes,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: widget.notes.trim().isEmpty ? p.inkMuted : p.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: OutlinedButton.icon(
                    onPressed: _startEditing,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: Text(l10n.commonEdit),
                  ),
                ),
              ],
            ),
    );
  }

  void _startEditing() {
    setState(() {
      _controller.text = widget.notes;
      _editing = true;
      _errors = const [];
    });
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSave(_controller.text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
      if (errors.isEmpty) _editing = false;
    });
  }
}
