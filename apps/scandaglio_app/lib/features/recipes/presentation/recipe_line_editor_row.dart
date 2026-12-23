import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/app_select_field.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Editable ingredient row inside a recipe form dialog.
class RecipeLineEditorRow extends StatelessWidget {
  const RecipeLineEditorRow({
    required this.draft,
    required this.ingredients,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final RecipeLineDraft draft;
  final List<Ingredient> ingredients;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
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

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 230,
            child: AppSelectField<String>(
              label: l10n.purchasesIngredientLabel,
              value: selected?.id,
              options: [
                for (final ing in ingredients)
                  SelectOption(value: ing.id, label: ing.name),
              ],
              onChanged: (value) {
                final changed = value != draft.ingredientId;
                final chosen = ingredients
                    .where((i) => i.id == value)
                    .firstOrNull;
                draft.ingredientId = value;
                if (chosen != null &&
                    (changed || !chosen.acceptsUnit(draft.unit))) {
                  draft.unit = chosen.dimension.baseUnit;
                }
                onChanged();
              },
            ),
          ),
          SizedBox(
            width: 130,
            child: TextField(
              controller: draft.quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.recipesQuantityLabel),
            ),
          ),
          SizedBox(
            width: 112,
            child: AppSelectField<Unit>(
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
            ),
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
    );
  }
}
