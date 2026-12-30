import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Editable draft state for one line inside the purchase editor card.
final class PurchaseLineDraft {
  PurchaseLineDraft({
    this.id,
    this.ingredientId,
    String ingredientName = '',
    String packCount = '1',
    String packSize = '1',
    Unit? unit,
    String totalPrice = '',
  }) : nameController = TextEditingController(text: ingredientName),
       nameFocusNode = FocusNode(),
       packCountController = TextEditingController(text: packCount),
       packSizeController = TextEditingController(text: packSize),
       totalPriceController = TextEditingController(text: totalPrice),
       unit = unit ?? Unit.kilogram;

  final String? id;
  String? ingredientId;
  Unit unit;
  final TextEditingController nameController;
  final FocusNode nameFocusNode;
  final TextEditingController packCountController;
  final TextEditingController packSizeController;
  final TextEditingController totalPriceController;

  /// Whether this newly added empty line has not been written into yet.
  bool get isUntouchedEmpty =>
      id == null &&
      ingredientId == null &&
      nameController.text.trim().isEmpty &&
      totalPriceController.text.trim().isEmpty &&
      packCountController.text.trim() == '1' &&
      packSizeController.text.trim() == '1';

  void dispose() {
    nameController.dispose();
    nameFocusNode.dispose();
    packCountController.dispose();
    packSizeController.dispose();
    totalPriceController.dispose();
  }
}
