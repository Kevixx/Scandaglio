import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Mutable form draft for one ingredient line inside a recipe editor.
final class RecipeLineDraft {
  RecipeLineDraft({
    this.id,
    this.ingredientId,
    String quantity = '',
    Unit? unit,
  }) : quantityController = TextEditingController(text: quantity),
       unit = unit ?? Unit.gram;

  final String? id;
  String? ingredientId;
  Unit unit;
  final TextEditingController quantityController;

  void dispose() {
    quantityController.dispose();
  }
}
