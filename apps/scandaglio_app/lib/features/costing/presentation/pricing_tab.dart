import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/price_analyzer_card.dart';
import 'package:scandaglio_app/features/costing/presentation/price_suggester_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Pricing & profit tab: price suggester and menu price analyzer
/// (US-403, US-404, US-405).
class PricingTab extends ConsumerStatefulWidget {
  const PricingTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  ConsumerState<PricingTab> createState() => _PricingTabState();
}

class _PricingTabState extends ConsumerState<PricingTab> {
  late final TextEditingController _menuPriceController;

  @override
  void initState() {
    super.initState();
    _menuPriceController = TextEditingController(
      text: widget.snapshot.recipe.menuPrice?.amount.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant PricingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.recipe.id != widget.snapshot.recipe.id) {
      _menuPriceController.text =
          widget.snapshot.recipe.menuPrice?.amount.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _menuPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggesterCard = PriceSuggesterCard(
      snapshot: widget.snapshot,
      onApplyMenuPrice: _applyMenuPrice,
    );
    final analyzerCard = PriceAnalyzerCard(
      snapshot: widget.snapshot,
      menuPriceController: _menuPriceController,
      onChanged: () => setState(() {}),
      onSaveMenuPrice: _applyMenuPrice,
    );

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1020),
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 780) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: suggesterCard),
                      const SizedBox(width: 16),
                      Expanded(child: analyzerCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    suggesterCard,
                    const SizedBox(height: 16),
                    analyzerCard,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyMenuPrice(Money price) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final recipe = widget.snapshot.recipe;
    final ws = widget.snapshot.workspace;
    final ingredientsById = await ref.read(allIngredientsMapProvider.future);
    final result = await ref.read(saveRecipeProvider)(
      id: recipe.id,
      workspaceId: ws.id,
      currency: ws.currency,
      name: recipe.name,
      portions: recipe.portions,
      qFactor: recipe.qFactor,
      menuPrice: price,
      notes: recipe.notes,
      ingredientsById: ingredientsById,
      lines: [
        for (final line in recipe.lines)
          RecipeLineInput(
            id: line.id,
            ingredientId: line.ingredientId,
            quantity: line.quantity,
          ),
      ],
    );
    if (!mounted) return;
    if (result.isOk) {
      setState(() => _menuPriceController.text = price.amount.toString());
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.pricingMenuPriceSaved)));
    }
  }
}
