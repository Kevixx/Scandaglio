import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scandaglio_app/app/providers.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Seeds the worked Spaghetti alla carbonara example from `docs/DOMAIN.md`
/// using the real domain use cases and localized labels.
final class SampleDataSeeder {
  const SampleDataSeeder(this._ref);

  final WidgetRef _ref;

  Future<void> seedCarbonara(AppLocalizations l10n) async {
    final workspace = await _ref.read(workspaceProvider.future);
    final saveIngredient = _ref.read(saveIngredientProvider);
    final savePurchase = _ref.read(savePurchaseProvider);
    final saveRecipe = _ref.read(saveRecipeProvider);
    final now = _ref.read(clockProvider).nowUtc();

    final spaghetti = (await saveIngredient(
      workspaceId: workspace.id,
      name: l10n.sampleSpaghetti,
      category: l10n.sampleCategoryPasta,
      dimension: Dimension.mass,
      yieldRate: Percentage.hundred,
    )).valueOrNull!; // Valid sample inputs always succeed.
    final guanciale = (await saveIngredient(
      workspaceId: workspace.id,
      name: l10n.sampleGuanciale,
      category: l10n.sampleCategoryMeat,
      dimension: Dimension.mass,
      yieldRate: Percentage.parsePercent('90'),
    )).valueOrNull!; // Valid sample inputs always succeed.
    final pecorino = (await saveIngredient(
      workspaceId: workspace.id,
      name: l10n.samplePecorino,
      category: l10n.sampleCategoryDairy,
      dimension: Dimension.mass,
      yieldRate: Percentage.hundred,
    )).valueOrNull!; // Valid sample inputs always succeed.
    final eggs = (await saveIngredient(
      workspaceId: workspace.id,
      name: l10n.sampleEggs,
      category: l10n.sampleCategoryEggs,
      dimension: Dimension.count,
      yieldRate: Percentage.hundred,
    )).valueOrNull!; // Valid sample inputs always succeed.

    final byId = {
      spaghetti.id: spaghetti,
      guanciale.id: guanciale,
      pecorino.id: pecorino,
      eggs.id: eggs,
    };

    await savePurchase(
      workspaceId: workspace.id,
      currency: workspace.currency,
      purchasedAt: now,
      supplier: l10n.sampleSupplier,
      ingredientsById: byId,
      lines: [
        PurchaseLineInput(
          ingredientId: spaghetti.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('2.40', workspace.currency),
        ),
        PurchaseLineInput(
          ingredientId: guanciale.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('18.00', workspace.currency),
        ),
        PurchaseLineInput(
          ingredientId: pecorino.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('1', Unit.kilogram),
          totalPrice: Money.parse('22.00', workspace.currency),
        ),
        PurchaseLineInput(
          ingredientId: eggs.id,
          packCount: Decimal.one,
          packSize: Quantity.parse('30', Unit.piece),
          totalPrice: Money.parse('7.50', workspace.currency),
        ),
      ],
    );

    await saveRecipe(
      workspaceId: workspace.id,
      currency: workspace.currency,
      name: l10n.sampleRecipeName,
      portions: Decimal.one,
      qFactor: Percentage.parsePercent('3'),
      menuPrice: Money.parse('12.00', workspace.currency),
      notes: l10n.sampleRecipeNotes,
      ingredientsById: byId,
      lines: [
        RecipeLineInput(
          ingredientId: spaghetti.id,
          quantity: Quantity.parse('100', Unit.gram),
        ),
        RecipeLineInput(
          ingredientId: guanciale.id,
          quantity: Quantity.parse('40', Unit.gram),
        ),
        RecipeLineInput(
          ingredientId: pecorino.id,
          quantity: Quantity.parse('20', Unit.gram),
        ),
        RecipeLineInput(
          ingredientId: eggs.id,
          quantity: Quantity.parse('2', Unit.piece),
        ),
      ],
    );
  }
}
