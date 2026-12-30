import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_draft.dart';
import 'package:scandaglio_app/features/purchases/presentation/purchase_line_editor_card.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/date_formatter.dart';
import 'package:scandaglio_app/shared/formatters/decimal_input_parser.dart';
import 'package:scandaglio_app/shared/localization/domain_localizer.dart';
import 'package:scandaglio_app/shared/widgets/inline_editor_card.dart';
import 'package:scandaglio_app/shared/widgets/responsive_header.dart';
import 'package:scandaglio_app/shared/widgets/scandaglio_date_picker.dart';
import 'package:scandaglio_app/shared/widgets/validation_banner.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// In-place inline editor card for creating or editing a [Purchase]
/// (shopping list) with unified item/ingredient autocomplete and top-inserted
/// slots (US-201, US-202).
class PurchaseEditorCard extends ConsumerStatefulWidget {
  const PurchaseEditorCard({
    required this.onSaved,
    required this.onCancel,
    this.initial,
    super.key,
  });

  final Purchase? initial;
  final ValueChanged<Purchase> onSaved;
  final VoidCallback onCancel;

  @override
  ConsumerState<PurchaseEditorCard> createState() => _PurchaseEditorCardState();
}

class _PurchaseEditorCardState extends ConsumerState<PurchaseEditorCard> {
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
    final ingredientsById =
        ref.read(allIngredientsMapProvider).asData?.value ?? const {};
    _supplierController = TextEditingController(text: initial?.supplier ?? '');
    _noteController = TextEditingController(text: initial?.note ?? '');
    _purchasedAt = initial?.purchasedAt ?? ref.read(clockProvider).nowUtc();
    if (initial != null && initial.lines.isNotEmpty) {
      for (final line in initial.lines) {
        final ing = ingredientsById[line.ingredientId];
        _drafts.add(
          PurchaseLineDraft(
            id: line.id,
            ingredientId: line.ingredientId,
            ingredientName: ing?.name ?? '',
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

    return InlineEditorCard(
      title: widget.initial == null
          ? l10n.purchasesFormNewTitle
          : l10n.purchasesFormEditTitle,
      saving: _saving,
      onCancel: widget.onCancel,
      onSave: _submit,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValidationBanner(messages: _errors),
          if (_errors.isNotEmpty) const SizedBox(height: 12),
          _buildHeaderFields(l10n, locale),
          const SizedBox(height: 16),
          _buildLinesHeader(l10n),
          const SizedBox(height: 4),
          Text(
            l10n.recipesAutoCreateHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _drafts.length; i++)
            PurchaseLineEditorCard(
              key: ValueKey(_drafts[i]),
              draft: _drafts[i],
              ingredients: ingredients,
              currency: currency,
              canRemove: _drafts.length > 1,
              onChanged: () => setState(() {}),
              onRemove: () => setState(() => _drafts.removeAt(i).dispose()),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderFields(AppLocalizations l10n, String locale) {
    final dateText = DateFormatter(locale).formatDate(_purchasedAt);
    final supplierField = TextField(
      controller: _supplierController,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: l10n.purchasesSupplierLabel),
    );
    final dateButton = OutlinedButton.icon(
      onPressed: _pickDate,
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text('${l10n.purchasesDateLabel}: $dateText'),
    );
    final noteField = TextField(
      controller: _noteController,
      decoration: InputDecoration(labelText: l10n.purchasesNoteLabel),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(
          context,
        ).scale(1).clamp(1.0, 3.0);
        if (constraints.maxWidth / textScale < 500) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              supplierField,
              const SizedBox(height: 12),
              dateButton,
              const SizedBox(height: 12),
              noteField,
            ],
          );
        }
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(width: 240, child: supplierField),
            dateButton,
            SizedBox(width: 220, child: noteField),
          ],
        );
      },
    );
  }

  Widget _buildLinesHeader(AppLocalizations l10n) => ResponsiveHeader(
    stackBelow: 440,
    leading: Text(
      l10n.purchasesLinesHeading,
      style: Theme.of(context).textTheme.titleSmall,
    ),
    trailing: OutlinedButton.icon(
      onPressed: () => setState(() => _drafts.insert(0, PurchaseLineDraft())),
      icon: const Icon(Icons.add, size: 18),
      label: Text(l10n.purchasesAddLine),
    ),
  );

  Future<void> _pickDate() async {
    final picked = await showScandaglioDatePicker(
      context: context,
      initialDate: _purchasedAt.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _purchasedAt = picked.toUtc());
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    const parser = DecimalInputParser();
    final workspace = await ref.read(workspaceProvider.future);
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);

    final inputs = <QuickPurchaseLineInput>[];
    for (final draft in _drafts) {
      final packs = parser.tryParse(draft.packCountController.text);
      final size = parser.tryParse(draft.packSizeController.text);
      final price = parser.tryParse(draft.totalPriceController.text);
      if (packs == null || size == null || price == null) {
        setState(() => _errors = [l10n.validationInvalidNumber]);
        return;
      }
      inputs.add(
        QuickPurchaseLineInput(
          id: draft.id,
          ingredientId: draft.ingredientId,
          ingredientName: draft.nameController.text,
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

    final result = await ref.read(savePurchaseWithIngredientsProvider)(
      id: widget.initial?.id,
      workspaceId: workspace.id,
      currency: workspace.currency,
      purchasedAt: _purchasedAt,
      supplier: _supplierController.text,
      note: _noteController.text,
      lines: inputs,
      existingIngredientsById: ingredientsById,
    );

    if (!mounted) return;
    switch (result) {
      case Ok<Purchase>(:final value):
        widget.onSaved(value);
      case Err<Purchase>(:final failure):
        setState(() {
          _saving = false;
          _errors = DomainLocalizer(l10n).failureMessages(failure);
        });
    }
  }
}
