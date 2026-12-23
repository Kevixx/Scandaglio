import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Displays one ingredient line in the recipe cost breakdown with a visual
/// cost-share bar and live `qty × usable unit cost` formula.
class CostingLineTile extends StatelessWidget {
  const CostingLineTile({
    required this.line,
    required this.ingredient,
    required this.scaledQuantity,
    required this.scaleFactor,
    required this.isTopDriver,
    super.key,
  });

  final LineCost line;
  final Ingredient? ingredient;
  final Quantity scaledQuantity;
  final Decimal scaleFactor;
  final bool isTopDriver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);
    final theme = Theme.of(context);
    final lineCost = line.cost;
    final scaledCost = lineCost == null ? null : lineCost * scaleFactor;
    final name = ingredient?.name ?? line.ingredientId;
    final subtitle = _subtitle(moneyFmt, pctFmt, qtyFmt, localizer, l10n);
    final shareFraction = line.share == null
        ? 0.0
        : double.parse(line.share!.fraction.toStringAsFixed(4)).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: isTopDriver
            ? p.accentSoft.withValues(alpha: 0.55)
            : p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTopDriver ? p.accent.withValues(alpha: 0.35) : p.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (isTopDriver)
                      StatusPill(
                        label: l10n.costingTopDriverBadge,
                        tone: PillTone.accent,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                scaledCost == null
                    ? l10n.commonNoPrice
                    : moneyFmt.format(scaledCost),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scaledCost == null ? p.danger : p.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (line.share != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: shareFraction,
                minHeight: 5,
                backgroundColor: p.border.withValues(alpha: 0.7),
                valueColor: AlwaysStoppedAnimation(
                  isTopDriver ? p.accent : p.inkMuted.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitle(
    MoneyFormatter moneyFmt,
    PercentageFormatter pctFmt,
    QuantityFormatter qtyFmt,
    DomainLocalizer localizer,
    AppLocalizations l10n,
  ) {
    final qtyText = qtyFmt.format(scaledQuantity);
    final epCost = line.epUnitCost;
    final share = line.share;
    if (epCost == null) return qtyText;
    final ing = ingredient;
    final unitDimension = ing?.dimension ?? scaledQuantity.dimension;
    final unitFmt = moneyFmt.formatUnitCost(epCost, unitDimension);
    final unitLabel = localizer.unit(unitFmt.displayUnit);
    final isCrossDim =
        ing != null &&
        scaledQuantity.dimension != ing.dimension &&
        ing.acceptsUnit(scaledQuantity.unit);
    final formula = isCrossDim
        ? l10n.costingLineConvertedFormula(
            qtyText,
            qtyFmt.formatFriendly(ing.toBaseQuantity(scaledQuantity)),
            unitFmt.price,
            unitLabel,
          )
        : l10n.costingLineFormula(qtyText, unitFmt.price, unitLabel);
    if (share == null) return formula;
    return '$formula • ${l10n.costingShareLabel(pctFmt.format(share))}';
  }
}
