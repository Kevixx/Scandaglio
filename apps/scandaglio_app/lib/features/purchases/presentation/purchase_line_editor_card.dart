import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Editable card for one line inside a shopping list purchase form.
class PurchaseLineEditorCard extends StatelessWidget {
  const PurchaseLineEditorCard({
    required this.draft,
    required this.ingredients,
    required this.currency,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final PurchaseLineDraft draft;
  final List<Ingredient> ingredients;
  final String currency;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final localizer = DomainLocalizer(l10n);
    final selected = ingredients
        .where((i) => i.id == draft.ingredientId)
        .firstOrNull;
    final availableUnits = selected == null
        ? Unit.values
        : selected.allowedUnits;
    final currentUnit = availableUnits.contains(draft.unit)
        ? draft.unit
        : availableUnits.first;
    final preview = _unitCostPreview(selected, locale, l10n);

    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(
                  context,
                ).scale(1).clamp(1.0, 3.0);
                final effectiveWidth = constraints.maxWidth / textScale;
                final ingredientField = _buildIngredientDropdown(
                  selected,
                  l10n,
                );
                final packsField = _buildNumericField(
                  controller: draft.packCountController,
                  label: l10n.purchasesPackCountLabel,
                );
                final sizeField = _buildNumericField(
                  controller: draft.packSizeController,
                  label: l10n.purchasesPackSizeLabel,
                );
                final unitField = _buildUnitDropdown(
                  currentUnit,
                  availableUnits,
                  localizer,
                  l10n,
                );
                final totalField = _buildNumericField(
                  controller: draft.totalPriceController,
                  label: l10n.purchasesTotalPriceLabel(currency),
                );
                final removeButton = canRemove
                    ? IconButton(
                        tooltip: l10n.commonRemove,
                        onPressed: onRemove,
                        icon: Semantics(
                          label: l10n.commonRemove,
                          child: const Icon(Icons.delete_outline),
                        ),
                      )
                    : null;

                if (effectiveWidth >= 560) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(width: 210, child: ingredientField),
                      SizedBox(width: 96, child: packsField),
                      SizedBox(width: 112, child: sizeField),
                      SizedBox(width: 116, child: unitField),
                      SizedBox(width: 140, child: totalField),
                      ?removeButton,
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: ingredientField),
                        if (removeButton != null) ...[
                          const SizedBox(width: 4),
                          removeButton,
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: packsField),
                        const SizedBox(width: 8),
                        Expanded(child: sizeField),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (effectiveWidth < 250) ...[
                      unitField,
                      const SizedBox(height: 10),
                      totalField,
                    ] else
                      Row(
                        children: [
                          Expanded(flex: 2, child: unitField),
                          const SizedBox(width: 8),
                          Expanded(flex: 3, child: totalField),
                        ],
                      ),
                  ],
                );
              },
            ),
            if (preview != null) ...[
              const SizedBox(height: 6),
              Text(
                preview,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientDropdown(Ingredient? selected, AppLocalizations l10n) {
    return AppSelectField<String>(
      label: l10n.purchasesIngredientLabel,
      value: selected?.id,
      options: [
        for (final ing in ingredients)
          SelectOption(value: ing.id, label: ing.name),
      ],
      onChanged: (value) {
        final changed = value != draft.ingredientId;
        final chosen = ingredients.where((i) => i.id == value).firstOrNull;
        draft.ingredientId = value;
        if (chosen != null && (changed || !chosen.acceptsUnit(draft.unit))) {
          draft.unit = defaultPackUnit(chosen.dimension);
        }
        onChanged();
      },
    );
  }

  Widget _buildUnitDropdown(
    Unit currentUnit,
    List<Unit> availableUnits,
    DomainLocalizer localizer,
    AppLocalizations l10n,
  ) => AppSelectField<Unit>(
    label: l10n.purchasesUnitLabel,
    value: currentUnit,
    options: [
      for (final unit in availableUnits)
        SelectOption(value: unit, label: localizer.unit(unit)),
    ],
    onChanged: (value) {
      draft.unit = value;
      onChanged();
    },
  );

  Widget _buildNumericField({
    required TextEditingController controller,
    required String label,
  }) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(labelText: label),
  );

  String? _unitCostPreview(
    Ingredient? ingredient,
    String locale,
    AppLocalizations l10n,
  ) {
    if (ingredient == null) return null;
    const parser = DecimalInputParser();
    final packs = parser.tryParse(draft.packCountController.text);
    final size = parser.tryParse(draft.packSizeController.text);
    final price = parser.tryParse(draft.totalPriceController.text);
    if (packs == null ||
        size == null ||
        price == null ||
        !packs.isPositive ||
        !size.isPositive ||
        price.isNegative) {
      return null;
    }
    final line = PurchaseLine(
      id: 'preview',
      ingredientId: ingredient.id,
      packCount: packs,
      packSize: Quantity(size, draft.unit),
      totalPrice: Money(price, currency),
    );
    final qtyFmt = QuantityFormatter(locale, l10n);
    final moneyFmt = MoneyFormatter(locale);
    final canConvert =
        draft.unit.dimension != ingredient.dimension &&
        ingredient.acceptsUnit(draft.unit);
    final baseQty = canConvert
        ? ingredient.toBaseQuantity(line.totalQuantity)
        : line.totalQuantity;
    final unitCost = line.totalPrice.dividedBy(baseQty.amount);
    final formatted = moneyFmt.formatUnitCost(unitCost, baseQty.dimension);
    final unitName = DomainLocalizer(l10n).unit(formatted.displayUnit);
    final qtyText = canConvert
        ? '${qtyFmt.formatFriendly(line.totalQuantity)} '
              '(= ${qtyFmt.formatFriendly(baseQty)})'
        : qtyFmt.formatFriendly(line.totalQuantity);
    return '$qtyText • '
        '${l10n.purchasesUnitCostPreview(formatted.price, unitName)}';
  }

  /// Sensible pack unit when an ingredient is chosen in a purchase line.
  static Unit defaultPackUnit(Dimension dimension) => switch (dimension) {
    Dimension.mass => Unit.kilogram,
    Dimension.volume => Unit.litre,
    Dimension.count => Unit.piece,
  };
}
