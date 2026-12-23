import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/widgets/section_card.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Card allowing the chef to adjust the target food cost % for one specific
/// recipe, overriding or resetting to the workspace default (US-409).
class RecipeTargetFoodCostCard extends StatefulWidget {
  const RecipeTargetFoodCostCard({
    required this.snapshot,
    required this.onSaveTarget,
    super.key,
  });

  final RecipeSnapshot snapshot;

  /// Persists a custom target food cost %, or clears it (`null`) to fall back
  /// to the workspace default. Returns localized validation errors if any.
  final Future<List<String>> Function(Percentage? target) onSaveTarget;

  @override
  State<RecipeTargetFoodCostCard> createState() =>
      _RecipeTargetFoodCostCardState();
}

class _RecipeTargetFoodCostCardState extends State<RecipeTargetFoodCostCard> {
  static const List<int> _presets = [20, 25, 28, 30, 35];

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
  void didUpdateWidget(covariant RecipeTargetFoodCostCard oldWidget) {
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
    final pctFmt = PercentageFormatter(locale);
    final effective = widget.snapshot.effectiveTargetFoodCost;
    final workspaceDefault = widget.snapshot.workspace.targetFoodCost;
    final defaultText = pctFmt.formatCompact(workspaceDefault);
    final effectiveText = pctFmt.formatCompact(effective);
    final parsed = const DecimalInputParser().tryParse(_controller.text);
    final parsedPct = parsed == null ? null : Percentage.fromPercent(parsed);

    return SectionCard(
      title: l10n.pricingRecipeTargetTitle,
      trailing: StatusPill(
        label: widget.snapshot.hasCustomTargetFoodCost
            ? l10n.pricingRecipeTargetCustomBadge(effectiveText)
            : l10n.pricingRecipeTargetDefaultBadge(defaultText),
        tone: widget.snapshot.hasCustomTargetFoodCost
            ? PillTone.accent
            : PillTone.neutral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pricingRecipeTargetSubtitle(defaultText),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          if (_errors.isNotEmpty) ...[
            ValidationBanner(messages: _errors),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 210,
                child: TextField(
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
                ),
              ),
              for (final preset in _presets)
                ChoiceChip(
                  label: Text('$preset%'),
                  selected:
                      parsedPct ==
                      Percentage.fromPercent(Decimal.fromInt(preset)),
                  onSelected: _saving
                      ? null
                      : (_) => setState(() {
                          _controller.text = '$preset';
                          _errors = const [];
                        }),
                ),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(l10n.pricingRecipeTargetSave),
              ),
              if (widget.snapshot.hasCustomTargetFoodCost)
                OutlinedButton(
                  onPressed: _saving ? null : _resetToDefault,
                  child: Text(l10n.pricingRecipeTargetReset(defaultText)),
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
    final errors = await widget.onSaveTarget(Percentage.fromPercent(parsed));
    if (!mounted) return;
    setState(() {
      _saving = false;
      _errors = errors;
    });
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
  }
}
