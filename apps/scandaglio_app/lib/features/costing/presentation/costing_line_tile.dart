import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Displays one ingredient line in the recipe cost breakdown, showing the
/// live `qty × usable unit cost` formula and highlighting top cost drivers.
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
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);
    final theme = Theme.of(context);
    final lineCost = line.cost;
    final scaledCost = lineCost == null ? null : lineCost * scaleFactor;
    final name = ingredient?.name ?? line.ingredientId;
    final subtitle = _subtitle(moneyFmt, pctFmt, qtyFmt, localizer, l10n);

    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: isTopDriver
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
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
                      Chip(
                        label: Text(l10n.costingTopDriverBadge),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Text(
            scaledCost == null
                ? l10n.commonNoPrice
                : moneyFmt.format(scaledCost),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scaledCost == null
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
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
    final unitFmt = moneyFmt.formatUnitCost(epCost, scaledQuantity.dimension);
    final formula = l10n.costingLineFormula(
      qtyText,
      unitFmt.price,
      localizer.unit(unitFmt.displayUnit),
    );
    if (share == null) return formula;
    return '$formula • ${l10n.costingShareLabel(pctFmt.format(share))}';
  }
}
