import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Card displaying one shopping list ([Purchase]) and its priced lines.
class PurchaseCard extends StatelessWidget {
  const PurchaseCard({
    required this.purchase,
    required this.ingredientsById,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Purchase purchase;
  final Map<String, Ingredient> ingredientsById;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final dateFmt = DateFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);

    final title = purchase.supplier.isEmpty
        ? l10n.purchasesDefaultSupplier
        : purchase.supplier;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${dateFmt.formatDate(purchase.purchasedAt)} • '
                        '${l10n.purchasesLineCount(purchase.lines.length)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  moneyFmt.format(purchase.total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l10n.commonEdit,
                  onPressed: onEdit,
                  icon: Semantics(
                    label: l10n.commonEdit,
                    child: const Icon(Icons.edit_outlined),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: onDelete,
                  icon: Semantics(
                    label: l10n.commonDelete,
                    child: const Icon(Icons.delete_outline),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            for (final line in purchase.lines)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 3),
                child: _buildLineRow(
                  line: line,
                  theme: theme,
                  moneyFmt: moneyFmt,
                  qtyFmt: qtyFmt,
                  localizer: localizer,
                  l10n: l10n,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineRow({
    required PurchaseLine line,
    required ThemeData theme,
    required MoneyFormatter moneyFmt,
    required QuantityFormatter qtyFmt,
    required DomainLocalizer localizer,
    required AppLocalizations l10n,
  }) {
    final ingredient = ingredientsById[line.ingredientId];
    final name = ingredient?.name ?? line.ingredientId;
    final packCountText = qtyFmt.formatDecimal(line.packCount);
    final packSizeText = qtyFmt.format(line.packSize);
    final packText = line.packCount == Decimal.one
        ? packSizeText
        : '$packCountText × $packSizeText';
    final unitPrice = moneyFmt.formatUnitCost(
      line.unitCost,
      line.packSize.dimension,
    );

    return Row(
      children: [
        Expanded(
          child: Text(name, style: theme.textTheme.bodyMedium),
        ),
        Text(
          packText,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          l10n.purchasesUnitCostPreview(
            unitPrice.price,
            localizer.unit(unitPrice.displayUnit),
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          moneyFmt.format(line.totalPrice),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
