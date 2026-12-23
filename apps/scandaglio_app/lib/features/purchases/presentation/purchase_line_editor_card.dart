import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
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
        : selected.dimension.units;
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildIngredientDropdown(selected, l10n),
                _buildNumericField(
                  width: 80,
                  controller: draft.packCountController,
                  label: l10n.purchasesPackCountLabel,
                ),
                _buildNumericField(
                  width: 96,
                  controller: draft.packSizeController,
                  label: l10n.purchasesPackSizeLabel,
                ),
                _buildUnitDropdown(
                  currentUnit,
                  availableUnits,
                  localizer,
                  l10n,
                ),
                _buildNumericField(
                  width: 120,
                  controller: draft.totalPriceController,
                  label: l10n.purchasesTotalPriceLabel(currency),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: l10n.commonRemove,
                    onPressed: onRemove,
                    icon: Semantics(
                      label: l10n.commonRemove,
                      child: const Icon(Icons.delete_outline),
                    ),
                  ),
              ],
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
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<String>(
        initialValue: selected?.id,
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.purchasesIngredientLabel),
        items: [
          for (final ing in ingredients)
            DropdownMenuItem(
              value: ing.id,
              child: Text(ing.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) {
          final chosen = ingredients.where((i) => i.id == value).firstOrNull;
          draft.ingredientId = value;
          if (chosen != null && !chosen.dimension.units.contains(draft.unit)) {
            draft.unit = defaultPackUnit(chosen.dimension);
          }
          onChanged();
        },
      ),
    );
  }

  Widget _buildUnitDropdown(
    Unit currentUnit,
    List<Unit> availableUnits,
    DomainLocalizer localizer,
    AppLocalizations l10n,
  ) => SizedBox(
    width: 112,
    child: DropdownButtonFormField<Unit>(
      initialValue: currentUnit,
      isExpanded: true,
      decoration: InputDecoration(labelText: l10n.purchasesUnitLabel),
      items: [
        for (final unit in availableUnits)
          DropdownMenuItem(value: unit, child: Text(localizer.unit(unit))),
      ],
      onChanged: (value) {
        if (value != null) {
          draft.unit = value;
          onChanged();
        }
      },
    ),
  );

  Widget _buildNumericField({
    required double width,
    required TextEditingController controller,
    required String label,
  }) => SizedBox(
    width: width,
    child: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(labelText: label),
    ),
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
    final moneyFmt = MoneyFormatter(locale);
    final formatted = moneyFmt.formatUnitCost(
      line.unitCost,
      ingredient.dimension,
    );
    final qtyFmt = QuantityFormatter(locale, l10n);
    final unitName = DomainLocalizer(l10n).unit(formatted.displayUnit);
    return '${qtyFmt.formatFriendly(line.totalQuantity)} • '
        '${l10n.purchasesUnitCostPreview(formatted.price, unitName)}';
  }

  /// Sensible pack unit when an ingredient is chosen in a purchase line.
  static Unit defaultPackUnit(Dimension dimension) => switch (dimension) {
    Dimension.mass => Unit.kilogram,
    Dimension.volume => Unit.litre,
    Dimension.count => Unit.piece,
  };
}
