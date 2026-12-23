import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/ingredients/presentation/ingredient_form_dialog.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_draft.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_editor_card.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Opens a dialog to create or edit a [Purchase] (shopping list).
Future<Purchase?> showPurchaseFormDialog(
  BuildContext context, {
  Purchase? initial,
}) => showDialog<Purchase>(
  context: context,
  builder: (_) => PurchaseFormDialog(initial: initial),
);

/// Shopping list editor with pack pricing and inline ingredient creation
/// (US-201, US-202).
class PurchaseFormDialog extends ConsumerStatefulWidget {
  const PurchaseFormDialog({this.initial, super.key});

  final Purchase? initial;

  @override
  ConsumerState<PurchaseFormDialog> createState() => _PurchaseFormDialogState();
}

class _PurchaseFormDialogState extends ConsumerState<PurchaseFormDialog> {
  late final TextEditingController _supplierController;
  late final TextEditingController _noteController;
  late DateTime _purchasedAt;
  final List<PurchaseLineDraft> _drafts = [];
  List<String> _errors = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _supplierController = TextEditingController(text: initial?.supplier ?? '');
    _noteController = TextEditingController(text: initial?.note ?? '');
    _purchasedAt = initial?.purchasedAt ?? ref.read(clockProvider).nowUtc();
    if (initial != null && initial.lines.isNotEmpty) {
      for (final line in initial.lines) {
        _drafts.add(
          PurchaseLineDraft(
            id: line.id,
            ingredientId: line.ingredientId,
            packCount: line.packCount.toString(),
            packSize: line.packSize.amount.toString(),
            unit: line.packSize.unit,
            totalPrice: line.totalPrice.amount.toString(),
          ),
        );
      }
    } else {
      _drafts.add(PurchaseLineDraft());
    }
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _noteController.dispose();
    for (final draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ingredients =
        ref.watch(ingredientsProvider).asData?.value ?? const [];
    final currency =
        ref.watch(workspaceProvider).asData?.value.currency ?? 'EUR';

    return AlertDialog(
      title: Text(
        widget.initial == null
            ? l10n.purchasesFormNewTitle
            : l10n.purchasesFormEditTitle,
      ),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ValidationBanner(messages: _errors),
              if (_errors.isNotEmpty) const SizedBox(height: 12),
              _buildHeaderFields(l10n, locale),
              const SizedBox(height: 16),
              _buildLinesHeader(l10n),
              const SizedBox(height: 8),
              for (var i = 0; i < _drafts.length; i++)
                PurchaseLineEditorCard(
                  draft: _drafts[i],
                  ingredients: ingredients,
                  currency: currency,
                  canRemove: _drafts.length > 1,
                  onChanged: () => setState(() {}),
                  onRemove: () => setState(() => _drafts.removeAt(i).dispose()),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }

  Widget _buildHeaderFields(AppLocalizations l10n, String locale) {
    final dateText = DateFormatter(locale).formatDate(_purchasedAt);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: 240,
          child: TextField(
            controller: _supplierController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.purchasesSupplierLabel),
          ),
        ),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text('${l10n.purchasesDateLabel}: $dateText'),
        ),
        SizedBox(
          width: 220,
          child: TextField(
            controller: _noteController,
            decoration: InputDecoration(labelText: l10n.purchasesNoteLabel),
          ),
        ),
      ],
    );
  }

  Widget _buildLinesHeader(AppLocalizations l10n) => Row(
    children: [
      Expanded(
        child: Text(
          l10n.purchasesLinesHeading,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      TextButton.icon(
        onPressed: _createIngredientInline,
        icon: const Icon(Icons.add_circle_outline, size: 18),
        label: Text(l10n.purchasesNewIngredientInline),
      ),
      const SizedBox(width: 4),
      OutlinedButton.icon(
        onPressed: () => setState(() => _drafts.add(PurchaseLineDraft())),
        icon: const Icon(Icons.add, size: 18),
        label: Text(l10n.purchasesAddLine),
      ),
    ],
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchasedAt.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _purchasedAt = picked.toUtc());
  }

  Future<void> _createIngredientInline() async {
    final created = await showIngredientFormDialog(context);
    if (created == null || !mounted) return;
    setState(() {
      final target = _drafts.where((d) => d.ingredientId == null).firstOrNull;
      final unit = PurchaseLineEditorCard.defaultPackUnit(created.dimension);
      if (target != null) {
        target
          ..ingredientId = created.id
          ..unit = unit;
      } else {
        _drafts.add(PurchaseLineDraft(ingredientId: created.id, unit: unit));
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final workspace = await ref.read(workspaceProvider.future);
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);

    final inputs = <PurchaseLineInput>[];
    for (final draft in _drafts) {
      final packs = parser.tryParse(draft.packCountController.text);
      final size = parser.tryParse(draft.packSizeController.text);
      final price = parser.tryParse(draft.totalPriceController.text);
      if (packs == null || size == null || price == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      inputs.add(
        PurchaseLineInput(
          id: draft.id,
          ingredientId: draft.ingredientId ?? '',
          packCount: packs,
          packSize: Quantity(size, draft.unit),
          totalPrice: Money(price, workspace.currency),
        ),
      );
    }

    setState(() {
      _saving = true;
      _errors = const [];
    });

    final result = await ref.read(savePurchaseProvider)(
      id: widget.initial?.id,
      workspaceId: workspace.id,
      currency: workspace.currency,
      purchasedAt: _purchasedAt,
      supplier: _supplierController.text,
      note: _noteController.text,
      lines: inputs,
      ingredientsById: ingredientsById,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Purchase>(:final value):
        Navigator.of(context).pop(value);
      case Err<Purchase>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }
}
