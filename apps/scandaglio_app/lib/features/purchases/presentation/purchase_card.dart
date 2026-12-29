import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Clean culinary-ledger card displaying one shopping list ([Purchase]) and
/// its priced lines.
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
    final p = AppPalette.of(context);
    final theme = Theme.of(context);
    final moneyFmt = MoneyFormatter(locale);
    final dateFmt = DateFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final localizer = DomainLocalizer(l10n);

    final title = purchase.supplier.isEmpty
        ? l10n.purchasesDefaultSupplier
        : purchase.supplier;

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(
                context,
              ).scale(1).clamp(1.0, 3.0);
              final headerInfo = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${dateFmt.formatDate(purchase.purchasedAt)} • '
                    '${l10n.purchasesLineCount(purchase.lines.length)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              );
              final totalText = Text(
                moneyFmt.format(purchase.total),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: p.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              );
              final actionIcons = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.commonEdit,
                    onPressed: onEdit,
                    icon: Semantics(
                      label: l10n.commonEdit,
                      child: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonDelete,
                    onPressed: onDelete,
                    icon: Semantics(
                      label: l10n.commonDelete,
                      child: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ),
                ],
              );
              if (constraints.maxWidth / textScale < 380) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    headerInfo,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: totalText),
                        actionIcons,
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: headerInfo),
                  const SizedBox(width: 12),
                  totalText,
                  const SizedBox(width: 6),
                  actionIcons,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Divider(color: p.border),
          const SizedBox(height: 6),
          for (final line in purchase.lines)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
              child: _buildLineRow(
                line: line,
                theme: theme,
                p: p,
                moneyFmt: moneyFmt,
                qtyFmt: qtyFmt,
                localizer: localizer,
                l10n: l10n,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLineRow({
    required PurchaseLine line,
    required ThemeData theme,
    required AppPalette p,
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

    final unitCostLabel = l10n.purchasesUnitCostPreview(
      unitPrice.price,
      localizer.unit(unitPrice.displayUnit),
    );
    final totalText = moneyFmt.format(line.totalPrice);
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: p.inkMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final totalStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 3.0);
        if (constraints.maxWidth / textScale >= 400) {
          return Row(
            children: [
              Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
              const SizedBox(width: 12),
              Text(packText, style: mutedStyle),
              const SizedBox(width: 14),
              Text(unitCostLabel, style: mutedStyle),
              const SizedBox(width: 14),
              Text(totalText, style: totalStyle),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveHeader(
              stackBelow: 220,
              verticalGap: 2,
              leading: Text(
                name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Text(totalText, style: totalStyle),
            ),
            const SizedBox(height: 2),
            Wrap(
              spacing: 10,
              runSpacing: 2,
              children: [
                Text(packText, style: mutedStyle),
                Text(unitCostLabel, style: mutedStyle),
              ],
            ),
          ],
        );
      },
    );
  }
}
