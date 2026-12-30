import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/app_palette.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/formatters/money_formatter.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Direct food-cost calculator row: autocomplete/free-text ingredient name,
/// quantity + unit, inline price per unit, and live calculated line cost.
class RecipeLineEditorRow extends StatelessWidget {
  const RecipeLineEditorRow({
    required this.draft,
    required this.ingredients,
    required this.apUnitCosts,
    required this.currency,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final RecipeLineDraft draft;
  final List<Ingredient> ingredients;
  final Map<String, Money> apUnitCosts;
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
    final matched = _matchedIngredient();

    final availableUnits = matched == null ? Unit.values : matched.allowedUnits;
    final currentUnit = availableUnits.contains(draft.unit)
        ? draft.unit
        : availableUnits.first;
    final priceUnits = matched == null
        ? currentUnit.dimension.units
        : matched.allowedUnits;
    final currentPriceUnit = priceUnits.contains(draft.priceUnit)
        ? draft.priceUnit
        : RecipeLineDraft.defaultPriceUnitFor(
            matched?.dimension ?? currentUnit.dimension,
          );
    final lineCost = _liveLineCost(matched);
    final highlighted = draft.isUntouchedEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: const EdgeInsetsDirectional.only(bottom: 10),
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: highlighted ? p.accentSoft : p.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.7) : p.border,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: LayoutBuilder(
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
          final quantityField = TextField(
            controller: draft.quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(labelText: l10n.recipesQuantityLabel),
          );
          final unitField = AppSelectField<Unit>(
            label: l10n.purchasesUnitLabel,
            value: currentUnit,
            options: [
              for (final unit in availableUnits)
                SelectOption(value: unit, label: localizer.unit(unit)),
            ],
            onChanged: (value) {
              draft.unit = value;
              if (matched == null &&
                  draft.priceUnit.dimension != value.dimension) {
                draft.priceUnit = RecipeLineDraft.defaultPriceUnitFor(
                  value.dimension,
                );
              }
              onChanged();
            },
          );
          final unitPriceField = TextField(
            controller: draft.unitPriceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              labelText: l10n.recipesUnitPriceLabel(currency),
            ),
          );
          final priceAmountField = TextField(
            controller: draft.priceAmountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(labelText: l10n.recipesPriceForLabel),
          );
          final pricePerField = AppSelectField<Unit>(
            label: l10n.purchasesUnitLabel,
            value: currentPriceUnit,
            options: [
              for (final unit in priceUnits)
                SelectOption(value: unit, label: localizer.unit(unit)),
            ],
            onChanged: (value) {
              draft.priceUnit = value;
              onChanged();
            },
          );
          final costText = Text(
            lineCost == null ? '—' : MoneyFormatter(locale).format(lineCost),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: lineCost == null ? p.inkMuted : p.accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
          final removeButton = canRemove
              ? IconButton(
                  tooltip: l10n.commonRemove,
                  onPressed: onRemove,
                  icon: Semantics(
                    label: l10n.commonRemove,
                    child: const Icon(Icons.delete_outline, size: 20),
                  ),
                )
              : null;

          if (effectiveWidth >= 660) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: 205, child: ingredientField),
                SizedBox(width: 100, child: quantityField),
                SizedBox(width: 96, child: unitField),
                SizedBox(width: 114, child: unitPriceField),
                SizedBox(width: 82, child: priceAmountField),
                SizedBox(width: 96, child: pricePerField),
                SizedBox(width: 72, child: costText),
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
                  Expanded(flex: 3, child: quantityField),
                  const SizedBox(width: 8),
                  Expanded(flex: 2, child: unitField),
                ],
              ),
              const SizedBox(height: 10),
              if (effectiveWidth < 280) ...[
                unitPriceField,
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: priceAmountField),
                    const SizedBox(width: 8),
                    Expanded(child: pricePerField),
                  ],
                ),
              ] else
                Row(
                  children: [
                    Expanded(flex: 3, child: unitPriceField),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: priceAmountField),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: pricePerField),
                  ],
                ),
              if (lineCost != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: costText,
                ),
              ],
            ],
          );
        },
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
      draft.unit = chosen.dimension.baseUnit;
    }
    final priceUnit = RecipeLineDraft.defaultPriceUnitFor(chosen.dimension);
    if (changed || !chosen.acceptsUnit(draft.priceUnit)) {
      draft.priceUnit = priceUnit;
    }
    final knownCost = apUnitCosts[chosen.id];
    if (knownCost != null &&
        (changed || draft.unitPriceController.text.trim().isEmpty)) {
      draft.priceAmountController.text = '1';
      draft.unitPriceController.text = RecipeLineDraft.formatUnitPrice(
        knownCost,
        draft.priceUnit,
      );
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

  Money? _liveLineCost(Ingredient? matched) {
    const parser = DecimalInputParser();
    final qty = parser.tryParse(draft.quantityController.text);
    final price = parser.tryParse(draft.unitPriceController.text);
    if (qty == null || !qty.isPositive) return null;
    if (price == null || price.isNegative) return null;

    final rawAmount = draft.priceAmountController.text.trim();
    final priceAmount = rawAmount.isEmpty
        ? Decimal.one
        : parser.tryParse(rawAmount);
    if (priceAmount == null || !priceAmount.isPositive) return null;

    final quantity = Quantity(qty, draft.unit);
    final apBaseCost = const UnitPriceCalculator().toBaseUnitCostFromAmount(
      price: Money(price, currency),
      amount: priceAmount,
      unit: draft.priceUnit,
      ingredient: matched,
    );
    if (apBaseCost == null) return null;

    if (matched != null && matched.acceptsUnit(draft.unit)) {
      final epBaseCost = matched.edibleUnitCost(apBaseCost);
      return epBaseCost * matched.toBaseQuantity(quantity).amount;
    }

    if (draft.unit.dimension != draft.priceUnit.dimension) return null;
    return apBaseCost * quantity.baseAmount;
  }
}
