import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Mutable form draft for one ingredient row inside the direct Recipe /
/// Food Cost Calculator. Supports picking an existing pantry item OR typing a
/// brand-new ingredient name with its inline unit price.
final class RecipeLineDraft {
  RecipeLineDraft({
    this.id,
    this.ingredientId,
    String ingredientName = '',
    String quantity = '',
    Unit? unit,
    String unitPrice = '',
    String priceAmount = '1',
    Unit? priceUnit,
  }) : nameController = TextEditingController(text: ingredientName),
       nameFocusNode = FocusNode(),
       quantityController = TextEditingController(text: quantity),
       unitPriceController = TextEditingController(text: unitPrice),
       priceAmountController = TextEditingController(text: priceAmount),
       unit = unit ?? Unit.gram,
       priceUnit =
           priceUnit ?? defaultPriceUnitFor((unit ?? Unit.gram).dimension);

  final String? id;
  String? ingredientId;
  Unit unit;
  Unit priceUnit;
  final TextEditingController nameController;
  final FocusNode nameFocusNode;
  final TextEditingController quantityController;
  final TextEditingController unitPriceController;
  final TextEditingController priceAmountController;

  /// Whether this newly added empty line has not been written into yet.
  bool get isUntouchedEmpty =>
      id == null &&
      ingredientId == null &&
      nameController.text.trim().isEmpty &&
      quantityController.text.trim().isEmpty &&
      unitPriceController.text.trim().isEmpty &&
      priceAmountController.text.trim() == '1';

  void dispose() {
    nameController.dispose();
    nameFocusNode.dispose();
    quantityController.dispose();
    unitPriceController.dispose();
    priceAmountController.dispose();
  }

  /// Friendly pricing unit for a measurement [dimension] (`kg`, `l`, `pc`).
  static Unit defaultPriceUnitFor(Dimension dimension) => switch (dimension) {
    Dimension.mass => Unit.kilogram,
    Dimension.volume => Unit.litre,
    Dimension.count => Unit.piece,
  };

  /// Formats a base-unit [Money] cost scaled to [displayUnit] for text input.
  static String formatUnitPrice(Money baseUnitCost, Unit displayUnit) {
    final scaled = (baseUnitCost * displayUnit.factorToBase).amount.round(
      scale: 2,
    );
    return scaled.toStringAsFixed(2);
  }
}
