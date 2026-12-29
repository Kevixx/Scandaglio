import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/features/costing/presentation/pricing_calculator_card.dart';
import 'package:scandaglio_app/features/recipes/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Pricing & profit tab: unified two-way Menu price <-> Food cost % calculator
/// with one-tap reset to the workspace default food cost % (US-403..405).
class PricingTab extends ConsumerWidget {
  const PricingTab({required this.snapshot, super.key});

  final RecipeSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: AlignmentDirectional.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 920),
      child: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          PricingCalculatorCard(
            snapshot: snapshot,
            onSaveMenuPrice: (price) => _saveMenuPrice(context, ref, price),
          ),
        ],
      ),
    ),
  );

  Future<void> _saveMenuPrice(
    BuildContext context,
    WidgetRef ref,
    Money price,
  ) async {
    final l10n = AppLocalizations.of(context)!; // App always installs l10n.
    final recipe = snapshot.recipe;
    final ws = snapshot.workspace;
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
    if (!context.mounted) return;
    if (result.isOk) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.pricingMenuPriceSaved)));
    }
  }
}
