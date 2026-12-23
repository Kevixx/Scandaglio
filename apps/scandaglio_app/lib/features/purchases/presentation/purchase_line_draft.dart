import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Editable draft state for one line inside the purchase form dialog.
final class PurchaseLineDraft {
  PurchaseLineDraft({
    this.id,
    this.ingredientId,
    String packCount = '1',
    String packSize = '1',
    Unit? unit,
    String totalPrice = '',
  }) : packCountController = TextEditingController(text: packCount),
       packSizeController = TextEditingController(text: packSize),
       totalPriceController = TextEditingController(text: totalPrice),
       unit = unit ?? Unit.kilogram;

  final String? id;
  String? ingredientId;
  Unit unit;
  final TextEditingController packCountController;
  final TextEditingController packSizeController;
  final TextEditingController totalPriceController;

  void dispose() {
    packCountController.dispose();
    packSizeController.dispose();
    totalPriceController.dispose();
  }
}
