import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_app/shared/widgets/help_info_icon.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Editable card for one line inside a shopping list purchase editor:
/// autocomplete/free-text ingredient (auto-created when new), packs, size,
/// unit, total price, and live AP unit-cost preview.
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
    final p = AppPalette.of(context);
    final selected = _matchedIngredient();
    final availableUnits = selected == null
        ? Unit.values
        : selected.allowedUnits;
    final currentUnit = availableUnits.contains(draft.unit)
        ? draft.unit
        : availableUnits.first;
    final preview = _unitCostPreview(selected, locale, l10n);
    final highlighted = draft.isUntouchedEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: highlighted ? p.accentSoft : p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.7) : p.border,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(
                context,
              ).scale(1).clamp(1.0, 3.0);
              final effectiveWidth = constraints.maxWidth / textScale;
              final ingredientField = _buildIngredientAutocomplete(
                context,
                l10n,
                p,
              );
              final packsField = _buildNumericField(
                controller: draft.packCountController,
                label: l10n.purchasesPackCountLabel,
              );
              final sizeField = _buildNumericField(
                controller: draft.packSizeController,
                label: l10n.purchasesPackSizeLabel(
                  localizer.unit(currentUnit),
                ),
                suffixIcon: HelpInfoIcon(
                  title: l10n.helpPurchasePacksTitle,
                  body: l10n.helpPurchasePacksBody,
                  semanticLabel: l10n.helpPurchasePacksTooltip,
                ),
              );
              final timesBadge = Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 4),
                child: Text(
                  '×',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: p.inkMuted,
                  ),
                ),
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

              if (effectiveWidth >= 600) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(width: 210, child: ingredientField),
                    SizedBox(width: 112, child: packsField),
                    timesBadge,
                    SizedBox(width: 156, child: sizeField),
                    SizedBox(width: 110, child: unitField),
                    SizedBox(width: 138, child: totalField),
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
                  if (effectiveWidth < 260) ...[
                    packsField,
                    const SizedBox(height: 10),
                    sizeField,
                  ] else
                    Row(
                      children: [
                        Expanded(flex: 4, child: packsField),
                        timesBadge,
                        Expanded(flex: 5, child: sizeField),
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
    );
  }

  Widget _buildIngredientAutocomplete(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p,
  ) => RawAutocomplete<Ingredient>(
    textEditingController: draft.nameController,
    focusNode: draft.nameFocusNode,
    displayStringForOption: (ing) => ing.name,
    optionsBuilder: (value) {
      final needle = value.text.trim().toLowerCase();
      if (needle.isEmpty) return ingredients.take(8);
      return ingredients
          .where((ing) => ing.name.toLowerCase().contains(needle))
          .take(8);
    },
    onSelected: _selectIngredient,
    fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) =>
        TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: l10n.recipesIngredientNameLabel,
          ),
          onChanged: (text) {
            final exact = _findByName(text);
            if (exact != null) {
              _selectIngredient(exact, overwriteText: false);
            } else {
              draft.ingredientId = null;
              onChanged();
            }
          },
        ),
    optionsViewBuilder: (context, onSelected, options) => Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 6,
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: p.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 220, maxWidth: 260),
          child: ListView.builder(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options.elementAt(index);
              return InkWell(
                onTap: () => onSelected(option),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Text(
                    option.name,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  void _selectIngredient(Ingredient chosen, {bool overwriteText = true}) {
    final changed = draft.ingredientId != chosen.id;
    draft.ingredientId = chosen.id;
    if (overwriteText) {
      draft.nameController.text = chosen.name;
    }
    if (changed || !chosen.acceptsUnit(draft.unit)) {
      draft.unit = defaultPackUnit(chosen.dimension);
    }
    onChanged();
  }

  Ingredient? _matchedIngredient() {
    final id = draft.ingredientId;
    if (id != null) {
      final found = ingredients.where((i) => i.id == id).firstOrNull;
      if (found != null) return found;
    }
    return _findByName(draft.nameController.text);
  }

  Ingredient? _findByName(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return null;
    for (final ing in ingredients) {
      if (ing.name.trim().toLowerCase() == lower) return ing;
    }
    return null;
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
    Widget? suffixIcon,
  }) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(labelText: label, suffixIcon: suffixIcon),
  );

  String? _unitCostPreview(
    Ingredient? ingredient,
    String locale,
    AppLocalizations l10n,
  ) {
    if (draft.nameController.text.trim().isEmpty && ingredient == null) {
      return null;
    }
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
      ingredientId: ingredient?.id ?? 'preview',
      packCount: packs,
      packSize: Quantity(size, draft.unit),
      totalPrice: Money(price, currency),
    );
    final qtyFmt = QuantityFormatter(locale, l10n);
    final moneyFmt = MoneyFormatter(locale);
    final canConvert =
        ingredient != null &&
        draft.unit.dimension != ingredient.dimension &&
        ingredient.acceptsUnit(draft.unit);
    final baseQty = canConvert
        ? ingredient.toBaseQuantity(line.totalQuantity)
        : line.totalQuantity.toBase();
    final unitCost = line.totalPrice.dividedBy(baseQty.amount);
    final formatted = moneyFmt.formatUnitCost(unitCost, baseQty.dimension);
    final unitName = DomainLocalizer(l10n).unit(formatted.displayUnit);
    final totalFriendly = qtyFmt.formatFriendly(line.totalQuantity);
    final breakdownPrefix = packs == Decimal.one
        ? totalFriendly
        : '${qtyFmt.formatDecimal(packs)} × '
              '${qtyFmt.format(line.packSize)} = $totalFriendly';
    final qtyText = canConvert
        ? '$breakdownPrefix (= ${qtyFmt.formatFriendly(baseQty)})'
        : breakdownPrefix;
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
