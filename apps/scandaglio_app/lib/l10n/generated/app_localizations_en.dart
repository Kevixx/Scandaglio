// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Scandaglio';

  @override
  String get workspaceDefaultName => 'My Kitchen';

  @override
  String get navRecipes => 'Recipes';

  @override
  String get navPurchases => 'Purchases';

  @override
  String get navIngredients => 'Ingredients';

  @override
  String get navGuide => 'How it works';

  @override
  String get navSettings => 'Settings';

  @override
  String get navSectionCore => 'Food cost';

  @override
  String get navSectionOptional => 'Optional · Pantry & stock';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get commonLoadSample => 'Load Carbonara sample';

  @override
  String get commonSampleLoaded => 'Sample data loaded.';

  @override
  String commonDeleteConfirmTitle(String itemName) {
    return 'Delete $itemName?';
  }

  @override
  String get commonDeleteConfirmBody =>
      'This removes the item from your lists.';

  @override
  String get commonNoPrice => 'No price yet';

  @override
  String get commonLearnHow => 'How it works';

  @override
  String commonPortionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String commonPortionsDecimal(String amount) {
    return '$amount portions';
  }

  @override
  String get dimensionMass => 'Weight (g / kg)';

  @override
  String get dimensionVolume => 'Volume (ml / l)';

  @override
  String get dimensionCount => 'Count (pc / dozen)';

  @override
  String get unitGram => 'g';

  @override
  String get unitKilogram => 'kg';

  @override
  String get unitMillilitre => 'ml';

  @override
  String get unitCentilitre => 'cl';

  @override
  String get unitDecilitre => 'dl';

  @override
  String get unitLitre => 'l';

  @override
  String get unitPiece => 'pc';

  @override
  String get unitDozen => 'dz';

  @override
  String get costingMethodLastPrice => 'Last price paid';

  @override
  String get costingMethodWeightedAverage => 'Weighted average';

  @override
  String get validationNameRequired => 'Please enter a name.';

  @override
  String get validationYieldOutOfRange =>
      'Yield must be greater than 0% and at most 100%.';

  @override
  String get validationPortionsTooSmall => 'Portions must be at least 1.';

  @override
  String get validationLinesRequired => 'Add at least one line.';

  @override
  String get validationQuantityNotPositive =>
      'Quantities must be greater than zero.';

  @override
  String get validationPriceNegative => 'Prices must not be negative.';

  @override
  String get validationUnknownIngredient =>
      'Choose an ingredient for every line.';

  @override
  String get validationUnitDimensionMismatch =>
      'Selected unit does not match the ingredient measurement type (set density or weight/piece to convert).';

  @override
  String get validationConversionFactorNotPositive =>
      'Density and weight per piece must be greater than zero.';

  @override
  String get validationPercentageOutOfRange =>
      'Percentage is outside the allowed range.';

  @override
  String get validationCurrencyMismatch =>
      'Currency does not match the workspace currency.';

  @override
  String get validationCurrencyInvalid =>
      'Enter a 3-letter ISO currency code (e.g. EUR).';

  @override
  String get validationInvalidNumber => 'Enter a valid number.';

  @override
  String get validationNotFound => 'This item could not be found.';

  @override
  String validationIngredientInUseRecipes(String recipes) {
    return 'Cannot delete: still used in recipes ($recipes). Remove it there first.';
  }

  @override
  String validationIngredientInUsePurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cannot delete: still used in $count purchases. Remove it there first.',
      one: 'Cannot delete: still used in 1 purchase. Remove it there first.',
    );
    return '$_temp0';
  }

  @override
  String validationIngredientInUseBoth(String recipes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cannot delete: still used in recipes ($recipes) and $count purchases. Remove it there first.',
      one:
          'Cannot delete: still used in recipes ($recipes) and 1 purchase. Remove it there first.',
    );
    return '$_temp0';
  }

  @override
  String get ingredientsTitle => 'Ingredients';

  @override
  String get ingredientsHintBanner =>
      'Optional pantry catalog — ingredients are also created automatically when you add a recipe. Set a direct price here, or record receipts in Purchases to track kitchen stock.';

  @override
  String get ingredientsAddButton => 'New ingredient';

  @override
  String get ingredientsEmptyTitle => 'No ingredients yet';

  @override
  String get ingredientsEmptyBody =>
      'Ingredients are the items you cook with (no prices here). Add them with their usable yield % after trimming, then record what you bought and paid in Purchases.';

  @override
  String get ingredientsFormNewTitle => 'New ingredient';

  @override
  String get ingredientsFormEditTitle => 'Edit ingredient';

  @override
  String get ingredientsNameLabel => 'Ingredient name';

  @override
  String get ingredientsCategoryLabel => 'Category (optional)';

  @override
  String get ingredientsDimensionLabel => 'Measured by';

  @override
  String get ingredientsYieldLabel => 'Usable yield (%)';

  @override
  String ingredientsYieldAmountLabel(String unit) {
    return 'Usable amount ($unit)';
  }

  @override
  String ingredientsYieldAmountHelper(
    String usable,
    String total,
    String percent,
  ) {
    return '$usable usable out of $total (= $percent)';
  }

  @override
  String ingredientsYieldAmountRangeHelper(String total) {
    return 'Enter a usable amount up to $total.';
  }

  @override
  String ingredientsYieldAmountExceedsError(String total) {
    return 'Usable amount must be greater than 0 and at most $total.';
  }

  @override
  String ingredientsDirectPriceLabel(String currency) {
    return 'Price ($currency, optional)';
  }

  @override
  String get ingredientsAdvancedToggle =>
      'Advanced options (waste %, category, unit conversions)';

  @override
  String get ingredientsConversionsHeading => 'Unit conversions (optional)';

  @override
  String get ingredientsDensityLabel => 'Density (g/ml)';

  @override
  String get ingredientsDensityHelper =>
      'Lets you mix g/kg and ml/l (e.g. olive oil 0.91).';

  @override
  String get ingredientsGramsPerPieceLabel => 'Weight per piece (g/pc)';

  @override
  String get ingredientsGramsPerPieceHelper =>
      'Lets you mix pc/dz and g/kg (e.g. egg 60).';

  @override
  String ingredientsDensityBadge(String value) {
    return '$value g/ml';
  }

  @override
  String ingredientsPieceWeightBadge(String value) {
    return '$value g/pc';
  }

  @override
  String ingredientsSuppliersLabel(String suppliers) {
    return 'Bought from: $suppliers';
  }

  @override
  String get ingredientsSearchHint => 'Search by name, category or supplier…';

  @override
  String get ingredientsSearchClearTooltip => 'Clear search';

  @override
  String get ingredientsFilterCategoryLabel => 'Category';

  @override
  String get ingredientsFilterAllCategories => 'All categories';

  @override
  String get ingredientsFilterSupplierLabel => 'Supplier';

  @override
  String get ingredientsFilterAllSuppliers => 'All suppliers';

  @override
  String get ingredientsFilterClearAll => 'Clear filters';

  @override
  String ingredientsFilterResultsCount(int shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      shown,
      locale: localeName,
      other: 'Showing $shown of $total ingredients',
      one: 'Showing 1 of $total ingredients',
    );
    return '$_temp0';
  }

  @override
  String get ingredientsFilterEmptyTitle => 'No matching ingredients';

  @override
  String get ingredientsFilterEmptyBody =>
      'Try adjusting your search text, category, or supplier filter.';

  @override
  String ingredientsYieldBadge(String percent) {
    return 'Yield $percent';
  }

  @override
  String ingredientsStockLabel(String quantity) {
    return 'Usable stock: $quantity';
  }

  @override
  String ingredientsEpCostLabel(String price, String unit) {
    return 'Usable cost: $price/$unit';
  }

  @override
  String ingredientsPaidToUsableCostLabel(
    String paid,
    String usable,
    String unit,
    String yield,
  ) {
    return 'Paid $paid/$unit → Usable $usable/$unit (÷ $yield)';
  }

  @override
  String get purchasesTitle => 'Shopping lists & purchases';

  @override
  String get purchasesHintBanner =>
      'This is where prices and stock live. Enter what you bought and paid on each trip — Scandaglio computes every ingredient\'s unit cost and updates how many plates your stock can make.';

  @override
  String get purchasesAddButton => 'New purchase';

  @override
  String get purchasesEmptyTitle => 'No purchases recorded';

  @override
  String get purchasesEmptyBody =>
      'Enter your grocery receipts or supplier deliveries with pack sizes and prices here. Recipes automatically use these prices and quantities.';

  @override
  String get purchasesFormNewTitle => 'New shopping list';

  @override
  String get purchasesFormEditTitle => 'Edit shopping list';

  @override
  String get purchasesSupplierLabel => 'Supplier / store (optional)';

  @override
  String get purchasesDateLabel => 'Purchase date';

  @override
  String get purchasesNoteLabel => 'Note (optional)';

  @override
  String get purchasesLinesHeading => 'Bought items';

  @override
  String get purchasesAddLine => 'Add item';

  @override
  String get purchasesNewIngredientInline => 'Create ingredient';

  @override
  String get purchasesIngredientLabel => 'Ingredient';

  @override
  String get purchasesPackCountLabel => 'Packs (qty)';

  @override
  String purchasesPackSizeLabel(String unit) {
    return 'Pack size ($unit)';
  }

  @override
  String get purchasesUnitLabel => 'Unit';

  @override
  String purchasesTotalPriceLabel(String currency) {
    return 'Line total ($currency)';
  }

  @override
  String purchasesUnitCostPreview(String price, String unit) {
    return '$price/$unit paid';
  }

  @override
  String get purchasesDefaultSupplier => 'Grocery run';

  @override
  String purchasesLineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get purchasesTotalLabel => 'Total';

  @override
  String get recipesTitle => 'Recipes & plate costing';

  @override
  String get recipesHintBanner =>
      'Calculate food cost right here: create a dish, type ingredients with their prices, and get instant plate cost, food cost %, and suggested menu price. Purchases & stock are optional.';

  @override
  String get recipesAddButton => 'New recipe';

  @override
  String get recipesEmptyTitle => 'No recipes yet';

  @override
  String get recipesEmptyBody =>
      'Create a recipe for 1 portion or a whole batch to see exact food cost per plate, suggested menu prices, profit per plate, and how many portions your stock can make.';

  @override
  String get recipesFormNewTitle => 'New recipe';

  @override
  String get recipesFormEditTitle => 'Edit recipe';

  @override
  String get recipesNameLabel => 'Recipe name';

  @override
  String get recipesPortionsLabel => 'Portions yielded';

  @override
  String recipesQFactorLabel(String defaultPercent) {
    return 'Q-factor % (blank = default $defaultPercent)';
  }

  @override
  String recipesMenuPriceLabel(String currency) {
    return 'Menu price incl. VAT ($currency, optional)';
  }

  @override
  String get recipesNotesLabel => 'Notes (optional)';

  @override
  String get recipesLinesHeading => 'Ingredients (usable / cleaned amounts)';

  @override
  String get recipesAddLine => 'Add ingredient';

  @override
  String get recipesQuantityLabel => 'Quantity';

  @override
  String get recipesIngredientNameLabel => 'Ingredient (pick or type new)';

  @override
  String recipesUnitPriceLabel(String currency) {
    return 'Price ($currency)';
  }

  @override
  String get recipesPriceForLabel => 'For';

  @override
  String get recipesLiveSummaryTitle => 'Live food cost preview';

  @override
  String recipesSuggestedMenuLabel(String target) {
    return 'Suggested menu ($target)';
  }

  @override
  String get recipesMoreOptionsLabel => 'More options (Q-factor %, notes)';

  @override
  String get recipesAutoCreateHint =>
      'Type any ingredient name and price — new ingredients are added to your pantry automatically.';

  @override
  String get recipesCardCostPerPlate => 'Cost / plate';

  @override
  String get recipesCardMenuPrice => 'Menu price';

  @override
  String get recipesCardFoodCost => 'Food cost';

  @override
  String get recipesCardProfit => 'Profit / plate';

  @override
  String get recipesCardMaxPortions => 'Stock allows';

  @override
  String get recipesUnpricedWarning =>
      'Some ingredients have no purchase yet — add them in Purchases so the plate cost is complete.';

  @override
  String get recipesDetailNotFound => 'Recipe not found.';

  @override
  String get recipesTabCosting => 'Cost & scaling';

  @override
  String get recipesTabPricing => 'Pricing & profit';

  @override
  String get recipesTabProduction => 'Stock & leftovers';

  @override
  String get costingScaleHeading => 'Scale recipe';

  @override
  String get costingScalePortionsLabel => 'Target portions';

  @override
  String costingBaseYieldLabel(String portions) {
    return 'Base recipe: $portions';
  }

  @override
  String get costingSubtotalLabel => 'Ingredients subtotal';

  @override
  String costingQFactorTileLabel(String percent) {
    return 'Q-factor ($percent)';
  }

  @override
  String costingQFactorRowLabel(String percent) {
    return 'Q-factor ($percent — salt, oil, spices)';
  }

  @override
  String costingBatchTotalLabel(String portions) {
    return 'Total for $portions';
  }

  @override
  String get costingTopDriverBadge => 'Top cost';

  @override
  String get costingEditLineTitle => 'Edit ingredient & price';

  @override
  String costingEditLineTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String get costingEditLinePurchasePriceNote =>
      'Changing the price also updates this ingredient\'s latest purchase cost (stock stays unchanged).';

  @override
  String costingEditLineBaseYieldHint(String portions) {
    return 'Dose is for the base recipe ($portions).';
  }

  @override
  String get recipesRenameTooltip => 'Rename recipe';

  @override
  String get costingEditQFactorTooltip => 'Edit Q-factor for this recipe';

  @override
  String costingQFactorSubtitle(String defaultPercent) {
    return 'Override the default ($defaultPercent) for this recipe, or leave blank to use the default.';
  }

  @override
  String get costingEditBasePortionsTooltip => 'Edit base portions';

  @override
  String get costingNotesHeading => 'Notes';

  @override
  String get costingNotesEmptyHint =>
      'Add kitchen notes (prep steps, plating, reminders…)';

  @override
  String costingShareLabel(String percent) {
    return '$percent of cost';
  }

  @override
  String costingLineFormula(String qty, String price, String unit) {
    return '$qty × $price/$unit usable';
  }

  @override
  String costingLineConvertedFormula(
    String qty,
    String converted,
    String price,
    String unit,
  ) {
    return '$qty (= $converted) × $price/$unit usable';
  }

  @override
  String get formulaBlockLabel => 'Formula';

  @override
  String get guideExampleLabel => 'Example';

  @override
  String costingFormulaSummary(
    String subtotal,
    String qFactorPercent,
    String qFactorAmount,
    String portions,
    String perPortion,
  ) {
    return 'Batch total  = $subtotal + $qFactorPercent Q-factor ($qFactorAmount)\nCost / plate = Batch total ÷ $portions = **$perPortion**';
  }

  @override
  String get pricingSuggesterTitle => 'Suggest a selling price';

  @override
  String pricingRecipeTargetReset(String defaultPercent) {
    return 'Use default ($defaultPercent)';
  }

  @override
  String get pricingModeAddPercent => 'Add % on cost';

  @override
  String get pricingModeFoodCost => 'Target food cost %';

  @override
  String get pricingAddPercentInputLabel => '% added on top of cost (e.g. 200)';

  @override
  String get pricingFoodCostInputLabel =>
      'Target food cost % of net price (e.g. 28)';

  @override
  String get pricingSuggestedNet => 'Net price (before VAT)';

  @override
  String pricingSuggestedGross(String vat) {
    return 'Menu price (incl. $vat VAT)';
  }

  @override
  String pricingFormulaAddPercent(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  ) {
    return 'Net price  = $cost × (1 + $percent) = **$net**\nMenu price = $net × (1 + $vat VAT) = **$gross**';
  }

  @override
  String pricingFormulaFoodCost(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  ) {
    return 'Net price  = $cost ÷ $percent = **$net**\nMenu price = $net × (1 + $vat VAT) = **$gross**';
  }

  @override
  String get pricingUseAsMenuPrice => 'Use as menu price';

  @override
  String get pricingAnalyzerTitle => 'Analyze your menu price';

  @override
  String get pricingCalculatorTitle => 'Menu price & food cost';

  @override
  String get pricingCalculatorSubtitle =>
      'Adjust either the menu price or the food cost % — the other updates live.';

  @override
  String get pricingFoodCostFieldLabel => 'Food cost (%)';

  @override
  String get pricingLinkedTooltip =>
      'Menu price and food cost % stay linked live';

  @override
  String pricingMenuPriceInputLabel(Object currency) {
    return 'Menu price incl. VAT ($currency)';
  }

  @override
  String get pricingSaveMenuPrice => 'Save menu price';

  @override
  String get pricingMenuPriceSaved => 'Menu price updated.';

  @override
  String get pricingNetPriceLabel => 'Net price (before VAT)';

  @override
  String pricingVatAmountLabel(String percent) {
    return 'VAT ($percent)';
  }

  @override
  String get pricingFoodCostLabel => 'Food cost %';

  @override
  String get pricingMarkupLabel => 'Added % on cost';

  @override
  String get pricingGrossProfitLabel => 'Profit / plate';

  @override
  String pricingFormulaAnalyze(
    String gross,
    String vat,
    String net,
    String cost,
    String profit,
  ) {
    return 'Net price    = $gross ÷ (1 + $vat VAT) = **$net**\nProfit/plate = $net − $cost = **$profit**\nFood cost %  = $cost ÷ $net';
  }

  @override
  String pricingOverTargetWarning(String target) {
    return 'Above your $target food cost target.';
  }

  @override
  String pricingWithinTarget(String target) {
    return 'Within your $target food cost target.';
  }

  @override
  String get productionSummaryTitle => 'Maximum portions from stock';

  @override
  String get productionFormulaSummary =>
      'Usable stock = Bought × Yield %\nMax portions = lowest (Usable stock ÷ Needed / portion)\nLeftover     = Usable stock − (Portions × Needed / portion)';

  @override
  String get productionLimitingLabel => 'Runs out first';

  @override
  String get productionPlanHeading => 'Plan production & leftovers';

  @override
  String get productionPlanPortionsLabel => 'Portions to make';

  @override
  String productionSetToMax(int count) {
    return 'Max ($count)';
  }

  @override
  String get productionAvailableColumn => 'Usable stock';

  @override
  String get productionNeededColumn => 'Needed';

  @override
  String get productionLeftoverColumn => 'Leftover';

  @override
  String productionShortageBadge(String amount) {
    return 'Short by $amount';
  }

  @override
  String productionAllowsLabel(String amount) {
    return 'Covers $amount';
  }

  @override
  String get settingsTitle => 'Workspace settings';

  @override
  String get settingsHintBanner =>
      'Defaults used across formulas: VAT is added to suggested menu prices and removed from menu prices before counting profit; Q-factor covers unmeasured salt, oil, and spices.';

  @override
  String get settingsWorkspaceNameLabel => 'Restaurant / workspace name';

  @override
  String get settingsCurrencyLabel => 'Currency (ISO code, e.g. EUR)';

  @override
  String get settingsVatLabel => 'Default VAT / IVA (%)';

  @override
  String get settingsTargetFoodCostLabel => 'Target food cost (%)';

  @override
  String get settingsDefaultQFactorLabel => 'Default Q-factor (%)';

  @override
  String get helpVatTitle => 'VAT / Sales tax';

  @override
  String get helpVatBody =>
      'Sales tax included in menu prices (e.g. 10% for Italian restaurant food). Scandaglio adds VAT when suggesting a menu price and removes it before calculating net revenue, profit, and food cost %.';

  @override
  String get helpVatTooltip => 'Explain VAT';

  @override
  String get helpQFactorTitle => 'Q-factor (seasoning buffer)';

  @override
  String get helpQFactorBody =>
      'Small percentage buffer (typically 2–5%) added on top of weighed ingredients to cover unmeasured staples like salt, pepper, cooking oil, or herbs. Set to 0% if you weigh everything directly.';

  @override
  String get helpQFactorTooltip => 'Explain Q-factor';

  @override
  String get helpPortionScalingTitle => 'Base vs. target portions';

  @override
  String get helpPortionScalingBody =>
      'Base recipe is how many portions your saved ingredient quantities make (e.g. a tray of lasagna = 8, or a single plate = 1) — it defines Cost / plate.\n\nTarget portions temporarily scales the ingredient list and batch total for prep (e.g. 25 plates for service) without changing your saved recipe.';

  @override
  String get helpPortionScalingTooltip => 'Explain base and target portions';

  @override
  String get helpUsableYieldTitle => 'Usable yield';

  @override
  String get helpUsableYieldBody =>
      '100% = no waste, 90% = 10% trim loss (e.g. rind, bones, or peel removed).\n\nEnter the usable share as % or switch to the unit (e.g. g) to type how much remains after cleaning. Lower yield increases the usable cost per unit (e.g. €18/kg at 90% → €20/kg usable).';

  @override
  String get helpUsableYieldTooltip => 'Explain usable yield';

  @override
  String get helpPurchasePacksTitle => 'Packs × Pack size';

  @override
  String get helpPurchasePacksBody =>
      'Packs (qty) is how many cartons, bottles, or bags you bought (e.g. 5).\n\nPack size is the amount inside each pack in the selected unit (e.g. 250 ml each).\n\nExample: 5 × 250 ml = 1.25 l total. Line total is what you paid for all 5 packs combined.';

  @override
  String get helpPurchasePacksTooltip => 'Explain packs and pack size';

  @override
  String get settingsCostingMethodLabel => 'Ingredient costing method';

  @override
  String get settingsSaved => 'Workspace settings saved.';

  @override
  String get settingsAppearanceHeading => 'Appearance & language';

  @override
  String get settingsKitchenHeading => 'Restaurant defaults';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeToggleTooltip => 'Switch light or dark theme';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSwitchTooltip => 'Switch language (English / Italiano)';

  @override
  String get onboardingStepPantry => '1. Pantry';

  @override
  String get onboardingStepPantrySub => 'Items & trim yield %';

  @override
  String get onboardingStepPurchases => '2. Purchases';

  @override
  String get onboardingStepPurchasesSub => 'Receipts, prices & stock';

  @override
  String get onboardingStepRecipes => '3. Recipes';

  @override
  String get onboardingStepRecipesSub => 'Plate cost, profit & leftovers';

  @override
  String get guideTitle => 'How Scandaglio works';

  @override
  String get guideWorkflowHeading => 'How Scandaglio fits together';

  @override
  String get guideDiagramTitle => 'How data connects';

  @override
  String get guideDiagramSubtitle =>
      'Start from any point and adjust anytime — every edit recalculates plate cost, profit, and stock live. Tap any card to jump straight in.';

  @override
  String get guideDiagramLegendBidirectional => 'Two-way live sync';

  @override
  String get guideDiagramLegendOptional => 'Optional entry';

  @override
  String get guideDiagramLegendInteractive => 'Tap any card to open';

  @override
  String guideDiagramOpenNodeSemantics(String section) {
    return 'Open $section';
  }

  @override
  String get guideShowMermaidSource => 'Show .mmd';

  @override
  String get guideHideMermaidSource => 'Hide .mmd';

  @override
  String get guideChartTitle => 'Where a menu price goes (Carbonara example)';

  @override
  String get guideChartSubtitle => 'Menu price: €12.00 incl. 10% VAT';

  @override
  String get guideChartCostSegment => 'Plate cost €2.04 (17%)';

  @override
  String get guideChartVatSegment => 'VAT 10% €1.09 (9%)';

  @override
  String get guideChartProfitSegment => 'Profit €8.87 (74%)';

  @override
  String get guideStep1Title => 'Recipes — live food cost hub';

  @override
  String get guideStep1Body =>
      'Start straight here or come back anytime to edit dishes, doses, and direct prices. New ingredients are saved to your pantry automatically, and updates flow straight to pricing and stock.';

  @override
  String get guideAreaAiTitle => 'AI draft — jump-start a recipe in seconds';

  @override
  String get guideAreaAiBody =>
      'Describe a dish in plain words to pre-fill ingredients, quantities, and estimated prices right in the Recipe editor — then adjust every number before saving.';

  @override
  String get guideStep2Title => 'Pricing & profit — tune targets & menu prices';

  @override
  String get guideStep2Body =>
      'Adjust a recipe\'s target food cost % or apply a suggested menu price incl. VAT anytime to save it back to the dish and inspect live profit per plate.';

  @override
  String get guideStep3Title =>
      'Ingredients — reusable pantry, prices & trim yield';

  @override
  String get guideStep3Body =>
      'Start by building your pantry or refine items auto-saved from recipes. Updating a direct price, trim waste %, or unit conversion recalculates every recipe that uses it.';

  @override
  String get guideStep4Title =>
      'Purchases — receipts, supplier costs & kitchen stock';

  @override
  String get guideStep4Body =>
      'Log grocery receipts or supplier deliveries before or after creating recipes (creating missing ingredients inline). Purchases update unit costs and unlock max plates, what runs out first, and leftovers.';

  @override
  String get mathTaxSymbol => 'VAT';

  @override
  String get mathSymPaidTotal =>
      'Total amount paid for the item on your receipt';

  @override
  String get mathSymBoughtQty => 'Total quantity bought (in g, ml, or pieces)';

  @override
  String get mathSymPaidUnitCost => 'Price paid per base unit before trimming';

  @override
  String get mathSymYield =>
      'Usable share left after peeling or trimming (e.g. 90% = 0.90)';

  @override
  String get mathSymLineQty =>
      'Cleaned, usable amount of each ingredient in the recipe';

  @override
  String get mathSymLineUnitCost => 'Usable cost per unit of each ingredient';

  @override
  String get mathSymSeasoningBuffer =>
      'Small % buffer for unmeasured salt, oil & spices (Q-factor, e.g. 3% = 0.03)';

  @override
  String get mathSymPortions => 'Number of portions the recipe makes';

  @override
  String get mathSymPlateCost => 'Total ingredient cost of one plate';

  @override
  String get mathSymMarkup =>
      'Percentage added on top of plate cost (e.g. +200% = 2.00)';

  @override
  String get mathSymTargetFc =>
      'Desired food cost share of the ex-VAT price (e.g. 28% = 0.28)';

  @override
  String get mathSymVat =>
      'Sales tax rate added to menu prices (e.g. 10% = 0.10)';

  @override
  String get mathSymMenuPrice =>
      'Selling price shown on the menu (VAT included)';

  @override
  String get mathSymNetPrice =>
      'Revenue you actually keep per plate after removing VAT';

  @override
  String get mathSymProfit =>
      'Gross profit left per plate (before staff, rent & utilities)';

  @override
  String get mathSymStock =>
      'Usable stock currently available for each ingredient';

  @override
  String get mathSymDosePerPlate =>
      'Usable amount of each ingredient needed for 1 plate';

  @override
  String get mathSymMaxPlates =>
      'Highest number of whole plates your stock can make (rounded down)';

  @override
  String get mathSymLeftover =>
      'Remaining usable stock after preparing N plates';

  @override
  String get mathOptionMarkupLabel => 'Option 1 — Adding a % on top of cost';

  @override
  String get mathOptionFoodCostLabel => 'Option 2 — Targeting a food cost %';

  @override
  String get mathOptionGrossLabel => 'Menu price with tax included';

  @override
  String get guideFormulasHeading => 'Formulas used everywhere';

  @override
  String get guideFormulaPaidUnitTitle => 'Paid unit price (from Purchases)';

  @override
  String get guideFormulaPaidUnitExpr =>
      'Paid unit price = Line total ÷ Total bought';

  @override
  String get guideFormulaPaidUnitExample =>
      '6 × 1 l Milk for **€12.00** → €12.00 ÷ 6 l = **€2.00 / l**';

  @override
  String get guideFormulaUsableUnitTitle =>
      'Usable (edible) unit cost (trim adjustment)';

  @override
  String get guideFormulaUsableUnitExpr =>
      'Usable unit cost = Paid unit price ÷ Yield %';

  @override
  String get guideFormulaUsableUnitExample =>
      'Guanciale at **€18.00/kg** with **90% yield** (10% rind removed) → €18.00 ÷ 0.90 = **€20.00 / kg usable**';

  @override
  String get guideFormulaPlateCostTitle => 'Cost per plate';

  @override
  String get guideFormulaPlateCostExpr =>
      'Subtotal     = Sum of (Usable qty × Usable unit cost)\nBatch total  = Subtotal × (1 + Q-factor %)\nCost / plate = Batch total ÷ Portions';

  @override
  String get guideFormulaPlateCostExample =>
      'Carbonara: **€1.98** × 1.03 (3% Q-factor) ÷ 1 portion = **€2.04 / plate**';

  @override
  String get guideFormulaSuggestPriceTitle => 'Suggested menu price';

  @override
  String get guideFormulaSuggestPriceExpr =>
      'Add % on cost      → Net   = Plate cost × (1 + Added %)\nTarget food cost % → Net   = Plate cost ÷ Food cost %\nMenu price         → Gross = Net × (1 + VAT %)';

  @override
  String get guideFormulaSuggestPriceExample =>
      '**€2.04** plate at **28%** food cost → **€7.28 net** × 1.10 (10% VAT) = **€8.01 menu**';

  @override
  String get guideFormulaProfitTitle => 'Profit & food cost % from menu price';

  @override
  String get guideFormulaProfitExpr =>
      'Net price    = Menu price ÷ (1 + VAT %)\nProfit/plate = Net price − Plate cost\nFood cost %  = Plate cost ÷ Net price\nAdded %      = Profit ÷ Plate cost';

  @override
  String get guideFormulaProfitExample =>
      '**€12.00** menu (10% VAT) → **€10.91 net** − €2.04 cost = **€8.87 profit** (**18.7%** food cost)';

  @override
  String get guideFormulaStockTitle => 'Portions from stock & leftovers';

  @override
  String get guideFormulaStockExpr =>
      'Usable stock = Bought × Yield %\nMax portions = lowest (Usable stock ÷ Needed / portion)\nLeftover     = Usable stock − (Portions × Needed / portion)';

  @override
  String get guideFormulaStockExample =>
      '1 kg Spaghetti (100 g/plate → **10**) caps Carbonara at **10 plates**; 900 g usable Guanciale − 400 g = **500 g leftover**';

  @override
  String get sampleSpaghetti => 'Spaghetti';

  @override
  String get sampleGuanciale => 'Guanciale';

  @override
  String get samplePecorino => 'Pecorino Romano';

  @override
  String get sampleEggs => 'Eggs';

  @override
  String get sampleCategoryPasta => 'Pasta';

  @override
  String get sampleCategoryMeat => 'Cured meat';

  @override
  String get sampleCategoryDairy => 'Dairy & cheese';

  @override
  String get sampleCategoryEggs => 'Eggs';

  @override
  String get sampleSupplier => 'Local Market';

  @override
  String get sampleRecipeName => 'Spaghetti alla carbonara';

  @override
  String get sampleRecipeNotes =>
      'Worked example from DOMAIN.md (90% guanciale yield, 3% Q-factor, 10% IVA).';

  @override
  String get syncCardTitle => 'Account & cloud sync';

  @override
  String get syncCardSubtitle =>
      'Sign in with the same account on Mac, iPhone, and Linux to keep recipes, ingredients, and purchases synced. Everything stays saved locally and works offline.';

  @override
  String get syncModeSignIn => 'Sign in';

  @override
  String get syncModeSignUp => 'Create account';

  @override
  String get syncEmailLabel => 'Email';

  @override
  String get syncPasswordLabel => 'Password';

  @override
  String get syncShowPasswordTooltip => 'Show password';

  @override
  String get syncHidePasswordTooltip => 'Hide password';

  @override
  String get syncSignInButton => 'Sign in';

  @override
  String get syncSignUpButton => 'Create account';

  @override
  String get syncSignOutButton => 'Sign out';

  @override
  String get syncNowButton => 'Sync now';

  @override
  String get syncStatusSignedOut => 'Local only';

  @override
  String get syncStatusSyncing => 'Syncing…';

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String get syncStatusError => 'Sync issue';

  @override
  String syncSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String syncLastSyncedAt(String timestamp) {
    return 'Last synced $timestamp';
  }

  @override
  String get syncNeverSynced => 'Not synced yet';

  @override
  String get syncOfflineNotice =>
      'You appear to be offline. Changes are saved safely on this device and will sync automatically once back online.';

  @override
  String syncConfirmationRequired(String email) {
    return 'Account created for $email. Check your inbox to confirm your email, then sign in.';
  }

  @override
  String get syncCompletedSnack => 'Workspace synced.';

  @override
  String get syncSignedOutSnack =>
      'Signed out. Your local data stays on this device.';

  @override
  String get syncNotEnabledNotice =>
      'Cloud sync is not enabled in this build. Your recipes, ingredients, and purchases stay saved locally on this device.';

  @override
  String get syncAuthInvalidCredentials => 'Incorrect email or password.';

  @override
  String get syncAuthEmailNotConfirmed =>
      'Confirm your email address from the link sent to your inbox before signing in.';

  @override
  String get syncAuthUserAlreadyExists =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get syncAuthWeakPassword =>
      'Password is too short — use at least 6 characters.';

  @override
  String get syncAuthSamePassword =>
      'Choose a password different from your current one.';

  @override
  String get syncAuthInvalidEmail => 'Enter a valid email address.';

  @override
  String get syncAuthRateLimited =>
      'Please wait a minute before requesting another email.';

  @override
  String get syncAuthNetworkError =>
      'Cannot reach Supabase right now. Check your internet connection.';

  @override
  String get syncAuthNotConfigured =>
      'Configure the Supabase connection first.';

  @override
  String get syncAuthUnknownError =>
      'Could not complete authentication. Please try again.';

  @override
  String get syncRemoteError =>
      'Sync could not complete right now. Please try again in a moment.';

  @override
  String get syncEmailPasswordRequired => 'Enter both email and password.';

  @override
  String get syncForgotPasswordButton => 'Forgot password?';

  @override
  String get syncForgotPasswordDialogTitle => 'Reset your password';

  @override
  String get syncForgotPasswordDialogBody =>
      'Enter your account email and we\'ll send you a reset link. Open the link from your inbox to choose a new password, then return here to sign in.';

  @override
  String get syncForgotPasswordSendButton => 'Send reset link';

  @override
  String syncResetEmailSentNotice(String email) {
    return 'If an account exists for $email, a password reset link is on its way. Open it to set a new password, then sign in.';
  }

  @override
  String get syncChangePasswordButton => 'Change password';

  @override
  String get syncChangePasswordDialogTitle => 'Change password';

  @override
  String get syncNewPasswordLabel => 'New password';

  @override
  String get syncConfirmPasswordLabel => 'Confirm new password';

  @override
  String get syncPasswordMismatchError => 'Passwords do not match.';

  @override
  String get syncPasswordUpdatedSnack => 'Password updated.';

  @override
  String get navGuideShort => 'Guide';

  @override
  String get settingsTextSizeLabel => 'Text size';

  @override
  String get settingsTextSizeDecreaseTooltip => 'Decrease text size';

  @override
  String get settingsTextSizeIncreaseTooltip => 'Increase text size';

  @override
  String get settingsTextSizeReset => 'Reset';

  @override
  String get settingsTextSizePreviewTitle => 'Spaghetti alla carbonara';

  @override
  String get settingsTextSizePreviewSubtitle =>
      'Cost per plate €2.04 · Menu €12.00 · 18.7% food cost';

  @override
  String updateSidebarPill(String version) {
    return '$version available';
  }

  @override
  String get updateDismissTooltip => 'Dismiss update notice';

  @override
  String updateBadgeSemanticLabel(String version) {
    return 'Update $version available';
  }

  @override
  String get updateCardTitle => 'App & updates';

  @override
  String updateCurrentVersionLabel(String version) {
    return 'Installed version $version';
  }

  @override
  String get updateStatusChecking => 'Checking…';

  @override
  String get updateStatusUpdating => 'Updating…';

  @override
  String get updateStatusUpToDate => 'Up to date';

  @override
  String updateStatusAvailable(String version) {
    return '$version available';
  }

  @override
  String get updateCheckNowButton => 'Check now';

  @override
  String get updateCheckFailedNotice =>
      'Couldn\'t reach GitHub right now. Try again when online.';

  @override
  String updateAvailableHeadline(String version) {
    return 'Scandaglio $version is ready';
  }

  @override
  String get updateActionMacos => 'Update now';

  @override
  String get updateActionIos => 'Open SideStore';

  @override
  String get updateActionOpenRelease => 'Open release';

  @override
  String get updateReleaseNotesButton => 'Release notes';

  @override
  String get updateHintMacos =>
      'Downloads and installs the new macOS app automatically, then reopens Scandaglio without touching your local data.';

  @override
  String get updateHintWindows =>
      'Downloads and installs the new Windows build automatically, then restarts Scandaglio without touching your local data.';

  @override
  String get updateHintIos =>
      'Connect to Wi-Fi with the WireGuard SideStore VPN active, then open SideStore, pull down to refresh your source, and tap Update on Scandaglio.';

  @override
  String get updateIosRequirementsNote =>
      'Note: for now, iOS can only be updated on Wi-Fi with the WireGuard SideStore VPN connected, from SideStore.';

  @override
  String updateLastCheckedJustNow(String time) {
    return 'Last checked: just now · $time';
  }

  @override
  String updateLastCheckedMinutesAgo(int minutes, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Last checked: $minutes min ago · $time',
      one: 'Last checked: 1 min ago · $time',
    );
    return '$_temp0';
  }

  @override
  String updateLastCheckedHoursAgo(int hours, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Last checked: $hours hours ago · $time',
      one: 'Last checked: 1 hour ago · $time',
    );
    return '$_temp0';
  }

  @override
  String updateLastCheckedAt(String timestamp) {
    return 'Last checked: $timestamp';
  }

  @override
  String get updateHintLinux =>
      'Runs update-scandaglio with live progress to rebuild and reopen Scandaglio, or run the command below from any terminal.';

  @override
  String get updateHintGeneric => 'Download the latest release from GitHub.';

  @override
  String get updateStageStarting => 'Starting updater…';

  @override
  String get updateStageDownloading => 'Downloading update…';

  @override
  String get updateStageBuilding => 'Building updated app…';

  @override
  String get updateStageInstalling => 'Installing update…';

  @override
  String get updateStageRestarting => 'Restarting Scandaglio…';

  @override
  String updateBytesProgress(String receivedMb, String totalMb) {
    return '$receivedMb / $totalMb MB';
  }

  @override
  String get updateFailedInlineNotice =>
      'Automatic update did not finish. Try again or open the release page to install manually.';

  @override
  String get updateMacosStartedSnack =>
      'Updating Scandaglio — the app will reopen once finished.';

  @override
  String get updateMacosFallbackSnack =>
      'Automatic installer wasn\'t available — opened the GitHub release page instead.';

  @override
  String get updateIosFallbackSnack =>
      'Couldn\'t open SideStore directly — opened the GitHub release page instead.';

  @override
  String get updateLaunchFailedSnack =>
      'Couldn\'t launch the updater or browser on this device.';

  @override
  String get updateCopyCommandTooltip => 'Copy command';

  @override
  String get updateCommandCopiedSnack => 'Update command copied to clipboard.';

  @override
  String get recipesAiDraftButton => 'AI draft';

  @override
  String get recipesAiShortButton => 'AI';

  @override
  String get aiSettingsTitle => 'AI recipe assistant';

  @override
  String get aiSettingsSubtitle =>
      'Scandaglio Cloud AI works automatically once you sign in (no API key needed). You can also switch to another cloud provider or local Ollama anytime.';

  @override
  String get aiSettingsProviderLabel => 'Provider';

  @override
  String get aiSettingsBaseUrlLabel => 'OpenAI-compatible base URL';

  @override
  String get aiSettingsModelLabel => 'Model ID';

  @override
  String get aiSettingsModelOptionalLabel =>
      'Model override (optional — blank uses Scandaglio default)';

  @override
  String get aiSettingsApiKeyLabel => 'API key (stored on this device only)';

  @override
  String get aiSettingsApiKeyOptionalLabel => 'API key (optional)';

  @override
  String get aiSettingsShowKeyTooltip => 'Show API key';

  @override
  String get aiSettingsHideKeyTooltip => 'Hide API key';

  @override
  String get aiSettingsSaveButton => 'Save endpoint';

  @override
  String get aiSettingsTestButton => 'Test connection';

  @override
  String get aiSettingsTestOk =>
      'Connection succeeded — model responded and endpoint saved.';

  @override
  String get aiSettingsSavedSnack =>
      'AI endpoint settings saved on this device.';

  @override
  String get aiStatusReady => 'Ready';

  @override
  String get aiStatusConnected => 'Connected';

  @override
  String get aiStatusSignInRequired => 'Sign in to use';

  @override
  String get aiStatusNotConfigured => 'Not set up';

  @override
  String get aiProviderSupabase =>
      'Scandaglio Cloud AI (built-in — no API key)';

  @override
  String get aiProviderGemini => 'Google Gemini (free tier)';

  @override
  String get aiProviderGroq => 'Groq (fast free tier)';

  @override
  String get aiProviderOpenRouter => 'OpenRouter (:free models)';

  @override
  String get aiProviderFeatherless => 'Featherless.ai';

  @override
  String get aiProviderHuggingFace => 'Hugging Face Router';

  @override
  String get aiProviderOllama => 'Ollama (local / Tailscale)';

  @override
  String get aiProviderCustom => 'Custom OpenAI-compatible';

  @override
  String get aiHintSupabase =>
      'Ready to use with your Scandaglio account — no API key needed on iPhone, Mac, or Linux. Leave Model override blank for the default model.';

  @override
  String get aiHintGemini =>
      'Generous free tier via Google AI Studio (aistudio.google.com). Strong Italian & English recipes.';

  @override
  String get aiHintGroq =>
      'Very fast free tier at console.groq.com — great for quick recipe iteration.';

  @override
  String get aiHintOpenRouter =>
      'Test dozens of models with one key (openrouter.ai). Models ending in :free cost nothing.';

  @override
  String get aiHintFeatherless =>
      'Access 50,000+ Hugging Face checkpoints via api.featherless.ai/v1 — paste any HF model ID.';

  @override
  String get aiHintHuggingFace =>
      'Use your HF token with :fastest or :cheapest suffix on router.huggingface.co/v1.';

  @override
  String get aiHintOllama =>
      '100% free & private, no API key needed. Use http://127.0.0.1:11434/v1 locally or your Omarchy Tailscale IP from iPhone/Mac.';

  @override
  String get aiHintCustom =>
      'Works with Cerebras, Mistral, LM Studio, DeepSeek, or any OpenAI /chat/completions endpoint.';

  @override
  String get aiChatTitle => 'AI recipe assistant';

  @override
  String get aiChatClearTooltip => 'Start new chat';

  @override
  String get aiChatConfigureTooltip => 'Switch provider or model';

  @override
  String get aiChatSignInBanner =>
      'Sign in to your Scandaglio account in Settings to use the AI recipe assistant.';

  @override
  String get aiChatSignInButton => 'Sign in';

  @override
  String get aiChatSetupBanner =>
      'AI recipe drafting requires an active Scandaglio Cloud connection.';

  @override
  String get aiChatOpenSettingsButton => 'Configure';

  @override
  String get aiChatEmptyBody =>
      'Describe a dish, number of portions, or dietary tweak. Every AI draft opens in the normal Recipe Editor so you can fix quantities, swap prices, and save.';

  @override
  String get aiChatExamplesHeading => 'Try a prompt';

  @override
  String get aiChatStarterTiramisu => 'Classic Tiramisu for 8 portions';

  @override
  String get aiChatStarterRisotto => 'Porcini mushroom risotto for 1 portion';

  @override
  String get aiChatStarterBurger => 'Smash burger with fries for 1 portion';

  @override
  String get aiChatInputHint => 'Describe a dish or ask for a change…';

  @override
  String get aiChatSendButton => 'Send';

  @override
  String get aiChatThinking => 'Drafting recipe…';

  @override
  String aiDraftPortionsBadge(String portions) {
    return '$portions port.';
  }

  @override
  String get aiDraftEditAndSaveButton => 'Edit & save recipe';

  @override
  String get aiErrorNotConfigured =>
      'AI recipe assistant is not available in offline-only builds.';

  @override
  String get aiErrorAuthRequired =>
      'Sign in under Settings → Account & cloud sync to use Scandaglio Cloud AI.';

  @override
  String get aiErrorInvalidApiKey =>
      'The provider rejected the API key (HTTP 401/403). Double-check your key in Settings.';

  @override
  String get aiErrorRateLimited =>
      'Free-tier rate limit reached (HTTP 429). Wait a moment or switch to another model in Settings.';

  @override
  String get aiErrorModelNotFound =>
      'Model or endpoint URL not found (HTTP 404). Check the Model ID and base URL in Settings.';

  @override
  String get aiErrorNetworkError =>
      'Couldn\'t reach the AI endpoint. Check your internet connection or make sure Ollama is running.';

  @override
  String get aiErrorInvalidResponse =>
      'The model returned an unexpected reply. Try again or switch to another model.';

  @override
  String get aiErrorServerError =>
      'The AI provider returned an error. Try again in a moment or switch models in Settings.';

  @override
  String get dataDangerCardTitle => 'Data & account';

  @override
  String get dataResetLocalTitle => 'Reset local database';

  @override
  String get dataResetLocalDescription =>
      'Clears all recipes, purchases, and ingredients stored on this device and starts with an empty kitchen. Does not delete your cloud account.';

  @override
  String get dataResetLocalButton => 'Reset local database';

  @override
  String get dataResetLocalDialogTitle => 'Reset local database?';

  @override
  String get dataResetLocalDialogBody =>
      'All recipes, purchases, and ingredients saved on this device will be permanently removed, and you will be signed out locally if connected. Your cloud account stays untouched.';

  @override
  String get dataResetLocalConfirmButton => 'Reset local data';

  @override
  String get dataResetLocalDoneSnack => 'Local database cleared.';

  @override
  String get dataDeleteAccountTitle => 'Delete cloud account';

  @override
  String dataDeleteAccountDescription(String email) {
    return 'Permanently deletes your Scandaglio account ($email) and all synced cloud data. This cannot be undone.';
  }

  @override
  String get dataDeleteAccountButton => 'Delete account';

  @override
  String get dataDeleteAccountDialogTitle => 'Delete account permanently?';

  @override
  String dataDeleteAccountDialogBody(String email) {
    return 'This permanently deletes $email and all cloud workspaces owned by this account. Type your email address below to confirm.';
  }

  @override
  String get dataDeleteAccountConfirmEmailLabel => 'Type your email to confirm';

  @override
  String get dataDeleteAccountAlsoWipeLocal =>
      'Also clear local database on this device';

  @override
  String get dataDeleteAccountConfirmButton => 'Delete permanently';

  @override
  String get dataDeleteAccountDoneSnack =>
      'Cloud account deleted. Your local copy stays on this device.';

  @override
  String get dataDeleteAccountAndLocalDoneSnack =>
      'Cloud account and local database deleted.';

  @override
  String get dataDeleteAccountReauthError =>
      'Your session expired. Sign out and sign back in, then try deleting your account again.';

  @override
  String get dataDeleteAccountFailedError =>
      'Could not delete your account right now. Your local data was not touched — please try again.';
}
