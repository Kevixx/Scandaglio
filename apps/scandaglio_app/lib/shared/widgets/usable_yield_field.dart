import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/help_info_icon.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Input mode for usable trim yield: direct percentage or a usable amount in
/// the preselected unit (≤ the reference quantity).
enum YieldInputMode { percent, unit }

/// Reusable usable-yield input with a clean `%` ↔ preselected-unit toggle.
class UsableYieldField extends StatelessWidget {
  const UsableYieldField({
    required this.controller,
    required this.mode,
    required this.onModeChanged,
    required this.unit,
    required this.referenceAmount,
    required this.referenceLabel,
    required this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  final TextEditingController controller;
  final YieldInputMode mode;
  final ValueChanged<YieldInputMode> onModeChanged;
  final Unit unit;
  final Decimal? referenceAmount;
  final String? referenceLabel;
  final VoidCallback onChanged;
  final VoidCallback? onSubmitted;
  final TextInputAction textInputAction;

  static const YieldCalculator _calculator = YieldCalculator();
  static const DecimalInputParser _parser = DecimalInputParser();

  /// Resolves [rawText] in [mode] against [referenceAmount] into an exact
  /// yield [Percentage]. Returns `null` when [rawText] is not a valid number.
  static Result<Percentage>? resolveYield({
    required String rawText,
    required YieldInputMode mode,
    required Decimal? referenceAmount,
  }) {
    final parsed = _parser.tryParse(rawText);
    if (parsed == null) return null;
    if (mode == YieldInputMode.percent) {
      final pct = Percentage.fromPercent(parsed);
      if (!pct.isWithinZeroExclusiveToHundred) {
        return const Err(
          ValidationFailure([ValidationCode.percentageOutOfRange]),
        );
      }
      return Ok(pct);
    }
    if (referenceAmount == null || !referenceAmount.isPositive) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    return _calculator.percentageFromUsableAmount(
      usableAmount: parsed,
      referenceAmount: referenceAmount,
    );
  }

  /// Formats a positive `Decimal` usable amount cleanly for text input.
  static String formatEditableAmount(Decimal amount) =>
      amount.round(scale: 2).toString();

  /// Converts [rawText] when toggling between [YieldInputMode.percent] and
  /// [YieldInputMode.unit] relative to [referenceAmount].
  static String convertOnModeSwitch({
    required String rawText,
    required YieldInputMode from,
    required YieldInputMode to,
    required Decimal? referenceAmount,
  }) {
    if (from == to || referenceAmount == null || !referenceAmount.isPositive) {
      return rawText;
    }
    final parsed = _parser.tryParse(rawText);
    if (parsed == null || !parsed.isPositive) return rawText;
    if (from == YieldInputMode.percent && to == YieldInputMode.unit) {
      if (parsed > Decimal.fromInt(100)) return rawText;
      final usable = _calculator.usableAmountOf(
        referenceAmount: referenceAmount,
        yieldRate: Percentage.fromPercent(parsed),
      );
      return formatEditableAmount(usable);
    }
    final result = _calculator.percentageFromUsableAmount(
      usableAmount: parsed,
      referenceAmount: referenceAmount,
    );
    return switch (result) {
      Ok<Percentage>(:final value) => const PercentageFormatter(
        'en',
      ).formatEditable(value),
      Err<Percentage>() => rawText,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final localizer = DomainLocalizer(l10n);
    final unitLabel = localizer.unit(unit);
    final ref = referenceAmount;
    final hasReference = ref != null && ref.isPositive;
    final refLabel =
        referenceLabel ??
        (hasReference
            ? QuantityFormatter(locale, l10n).format(Quantity(ref, unit))
            : null);

    String? helperText;
    String? errorText;
    if (mode == YieldInputMode.unit && refLabel != null) {
      final raw = controller.text.trim();
      final parsed = _parser.tryParse(raw);
      if (raw.isEmpty) {
        helperText = l10n.ingredientsYieldAmountRangeHelper(refLabel);
      } else if (parsed == null) {
        errorText = l10n.validationInvalidNumber;
      } else {
        final resolved = _calculator.percentageFromUsableAmount(
          usableAmount: parsed,
          referenceAmount: ref!,
        );
        switch (resolved) {
          case Ok<Percentage>(:final value):
            final usableText = QuantityFormatter(
              locale,
              l10n,
            ).format(Quantity(parsed, unit));
            final pctText = PercentageFormatter(locale).formatCompact(value);
            helperText = l10n.ingredientsYieldAmountHelper(
              usableText,
              refLabel,
              pctText,
            );
          case Err<Percentage>():
            errorText = l10n.ingredientsYieldAmountExceedsError(refLabel);
        }
      }
    }

    final field = TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      onChanged: (_) => onChanged(),
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      decoration: InputDecoration(
        labelText: mode == YieldInputMode.percent
            ? l10n.ingredientsYieldLabel
            : l10n.ingredientsYieldAmountLabel(unitLabel),
        suffixText: mode == YieldInputMode.percent ? '%' : unitLabel,
        suffixIcon: HelpInfoIcon(
          title: l10n.helpUsableYieldTitle,
          body: l10n.helpUsableYieldBody,
          semanticLabel: l10n.helpUsableYieldTooltip,
        ),
        helperText: errorText == null ? helperText : null,
        helperMaxLines: 3,
        errorText: errorText,
        errorMaxLines: 3,
      ),
    );

    final toggle = SegmentedButton<YieldInputMode>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      segments: [
        const ButtonSegment<YieldInputMode>(
          value: YieldInputMode.percent,
          label: Text('%'),
        ),
        ButtonSegment<YieldInputMode>(
          value: YieldInputMode.unit,
          enabled: hasReference,
          label: Text(unitLabel),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) => onModeChanged(selection.first),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 3.0);
        if (constraints.maxWidth / textScale < 290) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              const SizedBox(height: 8),
              Align(alignment: AlignmentDirectional.centerEnd, child: toggle),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: field),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 6),
              child: toggle,
            ),
          ],
        );
      },
    );
  }
}
