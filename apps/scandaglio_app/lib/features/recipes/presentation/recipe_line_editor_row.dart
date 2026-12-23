import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/features/recipes/presentation/recipe_line_draft.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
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
        : selected.dimension.units;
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
            child: DropdownButtonFormField<String>(
              initialValue: selected?.id,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.purchasesIngredientLabel,
              ),
              items: [
                for (final ing in ingredients)
                  DropdownMenuItem(
                    value: ing.id,
                    child: Text(ing.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                final chosen = ingredients
                    .where((i) => i.id == value)
                    .firstOrNull;
                draft.ingredientId = value;
                if (chosen != null &&
                    !chosen.dimension.units.contains(draft.unit)) {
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
            child: DropdownButtonFormField<Unit>(
              initialValue: currentUnit,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.purchasesUnitLabel),
              items: [
                for (final unit in availableUnits)
                  DropdownMenuItem(
                    value: unit,
                    child: Text(localizer.unit(unit)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  draft.unit = value;
                  onChanged();
                }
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
