import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Compact tappable pill showing the recipe's active food cost target
/// (`Default: 30%` or `Custom: 15%`), paired with a one-tap reset link when
/// customized (US-409).
class RecipeTargetBadgeControl extends StatelessWidget {
  const RecipeTargetBadgeControl({
    required this.snapshot,
    required this.expanded,
    required this.saving,
    required this.onToggleEdit,
    required this.onResetToDefault,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final bool expanded;
  final bool saving;
  final VoidCallback onToggleEdit;
  final VoidCallback onResetToDefault;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final pctFmt = PercentageFormatter(locale);
    final p = AppPalette.of(context);
    final isCustom = snapshot.hasCustomTargetFoodCost;
    final defaultText = pctFmt.formatCompact(snapshot.workspace.targetFoodCost);
    final effectiveText = pctFmt.formatCompact(
      snapshot.effectiveTargetFoodCost,
    );
    final label = isCustom
        ? l10n.pricingRecipeTargetCustomBadge(effectiveText)
        : l10n.pricingRecipeTargetDefaultBadge(defaultText);
    final bg = isCustom || expanded ? p.accentSoft : p.surfaceSubtle;
    final fg = isCustom || expanded ? p.accent : p.inkMuted;
    final border = isCustom || expanded
        ? p.accent.withValues(alpha: 0.4)
        : p.border;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Tooltip(
          message: l10n.pricingRecipeTargetTitle,
          child: Semantics(
            button: true,
            label: l10n.pricingRecipeTargetTitle,
            child: Material(
              color: bg,
              shape: StadiumBorder(side: BorderSide(color: border)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: saving ? null : onToggleEdit,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: fg,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        expanded ? Icons.close : Icons.edit_outlined,
                        size: 14,
                        color: fg,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (isCustom && !expanded)
          TextButton(
            onPressed: saving ? null : onResetToDefault,
            style: TextButton.styleFrom(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(l10n.pricingRecipeTargetReset(defaultText)),
          ),
      ],
    );
  }
}

/// Compact inline override bar expanded inside `PricingCalculatorCard` only
/// when the chef wants to rewrite a recipe's target food cost % or reset it to
/// the restaurant default (US-409).
class RecipeTargetInlineEditor extends StatefulWidget {
  const RecipeTargetInlineEditor({
    required this.snapshot,
    required this.onSaveTarget,
    required this.onClose,
    super.key,
  });

  final RecipeSnapshot snapshot;
  final Future<List<String>> Function(Percentage? target) onSaveTarget;
  final VoidCallback onClose;

  @override
  State<RecipeTargetInlineEditor> createState() =>
      _RecipeTargetInlineEditorState();
}

class _RecipeTargetInlineEditorState extends State<RecipeTargetInlineEditor> {
  late final TextEditingController _controller;
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _editableText(widget.snapshot.effectiveTargetFoodCost),
    );
  }

  @override
  void didUpdateWidget(covariant RecipeTargetInlineEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id ||
        oldWidget.snapshot.effectiveTargetFoodCost !=
            widget.snapshot.effectiveTargetFoodCost) {
      _controller.text = _editableText(widget.snapshot.effectiveTargetFoodCost);
      _errors = const [];
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _editableText(Percentage pct) =>
      const PercentageFormatter('en').formatEditable(pct);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final defaultText = PercentageFormatter(
      locale,
    ).formatCompact(widget.snapshot.workspace.targetFoodCost);

    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.pricingRecipeTargetSubtitle(defaultText),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: p.inkMuted),
          ),
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: 10),
            ValidationBanner(messages: _errors),
          ],
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final field = TextField(
                controller: _controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() => _errors = const []),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.pricingRecipeTargetInputLabel,
                  suffixText: '%',
                ),
              );
              final actions = Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: _saving ? null : widget.onClose,
                    child: Text(l10n.commonCancel),
                  ),
                  if (widget.snapshot.hasCustomTargetFoodCost)
                    OutlinedButton(
                      onPressed: _saving ? null : _resetToDefault,
                      child: Text(l10n.pricingRecipeTargetReset(defaultText)),
                    ),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(l10n.pricingRecipeTargetSave),
                  ),
                ],
              );

              if (constraints.maxWidth < 460) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    field,
                    const SizedBox(height: 10),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: actions,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  SizedBox(width: 220, child: field),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: actions,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final raw = _controller.text.trim();
    Percentage? nextTarget;
    if (raw.isNotEmpty) {
      final parsed = const DecimalInputParser().tryParse(raw);
      if (parsed == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      nextTarget = Percentage.fromPercent(parsed);
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSaveTarget(nextTarget);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
    if (errors.isEmpty) {
      widget.onClose();
    }
  }

  Future<void> _resetToDefault() async {
    setState(() {
      _saving = true;
      _errors = const [];
    });
    final errors = await widget.onSaveTarget(null);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
    if (errors.isEmpty) {
      widget.onClose();
    }
  }
}
