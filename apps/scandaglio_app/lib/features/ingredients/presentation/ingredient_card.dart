import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/percentage_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/status_pill.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Clean pantry card displaying one [Ingredient] with yield, paid → usable
/// unit cost, and usable stock.
class IngredientCard extends StatelessWidget {
  const IngredientCard({
    required this.ingredient,
    required this.apUnitCost,
    required this.availableEp,
    required this.onEdit,
    required this.onDelete,
    this.suppliers = const {},
    super.key,
  });

  final Ingredient ingredient;
  final Money? apUnitCost;
  final Quantity? availableEp;
  final Set<String> suppliers;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = AppPalette.of(context);
    final localizer = DomainLocalizer(l10n);
    final moneyFmt = MoneyFormatter(locale);
    final pctFmt = PercentageFormatter(locale);
    final qtyFmt = QuantityFormatter(locale, l10n);
    final theme = Theme.of(context);

    final costLabel = _costLabel(moneyFmt, pctFmt, localizer, l10n);
    final stock = availableEp ?? Quantity.zero(ingredient.dimension);

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      ingredient.name,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (ingredient.category.isNotEmpty)
                      StatusPill(label: ingredient.category),
                    StatusPill(
                      label: l10n.ingredientsYieldBadge(
                        pctFmt.formatCompact(ingredient.yieldRate),
                      ),
                      tone: ingredient.yieldRate == Percentage.hundred
                          ? PillTone.neutral
                          : PillTone.accent,
                    ),
                    if (ingredient.densityGPerMl != null)
                      StatusPill(
                        label: l10n.ingredientsDensityBadge(
                          qtyFmt.formatDecimal(
                            ingredient.densityGPerMl!, // Checked non-null.
                          ),
                        ),
                      ),
                    if (ingredient.gramsPerPiece != null)
                      StatusPill(
                        label: l10n.ingredientsPieceWeightBadge(
                          qtyFmt.formatDecimal(
                            ingredient.gramsPerPiece!, // Checked non-null.
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 18,
                  runSpacing: 4,
                  children: [
                    Text(
                      costLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: apUnitCost == null ? p.inkMuted : p.accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (!stock.isZero)
                      Text(
                        l10n.ingredientsStockLabel(
                          qtyFmt.formatFriendly(stock),
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.inkMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    if (suppliers.isNotEmpty)
                      Text(
                        l10n.ingredientsSuppliersLabel(
                          (suppliers.toList()..sort()).join(', '),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.inkMuted,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: l10n.commonEdit,
            icon: Semantics(
              label: l10n.commonEdit,
              child: const Icon(Icons.edit_outlined, size: 20),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: l10n.commonDelete,
            icon: Semantics(
              label: l10n.commonDelete,
              child: const Icon(Icons.delete_outline, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  String _costLabel(
    MoneyFormatter moneyFmt,
    PercentageFormatter pctFmt,
    DomainLocalizer localizer,
    AppLocalizations l10n,
  ) {
    final ap = apUnitCost;
    if (ap == null) return l10n.commonNoPrice;
    final usable = ingredient.edibleUnitCost(ap);
    final usableFmt = moneyFmt.formatUnitCost(usable, ingredient.dimension);
    final unitName = localizer.unit(usableFmt.displayUnit);
    if (ingredient.yieldRate == Percentage.hundred) {
      return l10n.ingredientsEpCostLabel(usableFmt.price, unitName);
    }
    final paidFmt = moneyFmt.formatUnitCost(ap, ingredient.dimension);
    return l10n.ingredientsPaidToUsableCostLabel(
      paidFmt.price,
      usableFmt.price,
      unitName,
      pctFmt.formatCompact(ingredient.yieldRate),
    );
  }
}
