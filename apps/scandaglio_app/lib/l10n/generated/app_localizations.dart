import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// Application name shown in window title and app bar.
  ///
  /// In en, this message translates to:
  /// **'Scandaglio'**
  String get appTitle;

  /// Default restaurant workspace name created on first launch.
  ///
  /// In en, this message translates to:
  /// **'My Kitchen'**
  String get workspaceDefaultName;

  /// Navigation label for the Recipes section.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get navRecipes;

  /// Navigation label for the Purchases / shopping lists section.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get navPurchases;

  /// Navigation label for the Ingredients catalog section.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get navIngredients;

  /// Navigation label for the Guide and Formulas reference screen.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get navGuide;

  /// Navigation label for the Workspace Settings section.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Sidebar section label for the primary recipe food costing area.
  ///
  /// In en, this message translates to:
  /// **'Food cost'**
  String get navSectionCore;

  /// Sidebar section label indicating Ingredients and Purchases are optional tools.
  ///
  /// In en, this message translates to:
  /// **'Optional · Pantry & stock'**
  String get navSectionOptional;

  /// Generic save action button label.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic cancel action button label.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic confirmation button on informational dialogs.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Generic edit action tooltip or button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// Generic delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic add action label.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// Generic remove line tooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// Apply a calculated suggestion.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// Generic loading indicator text.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// Fallback error message when an unexpected error occurs.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonErrorGeneric;

  /// Action to seed the worked example from DOMAIN.md.
  ///
  /// In en, this message translates to:
  /// **'Load Carbonara sample'**
  String get commonLoadSample;

  /// Confirmation snackbar after loading the Carbonara sample.
  ///
  /// In en, this message translates to:
  /// **'Sample data loaded.'**
  String get commonSampleLoaded;

  /// Dialog title asking confirmation before deleting an item.
  ///
  /// In en, this message translates to:
  /// **'Delete {itemName}?'**
  String commonDeleteConfirmTitle(String itemName);

  /// Confirmation explanation shown before deleting an item.
  ///
  /// In en, this message translates to:
  /// **'This removes the item from your lists.'**
  String get commonDeleteConfirmBody;

  /// Badge shown when an ingredient has no price yet.
  ///
  /// In en, this message translates to:
  /// **'No price yet'**
  String get commonNoPrice;

  /// Compact button inside inline help banners linking to the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get commonLearnHow;

  /// Localized count of whole portions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion} other{{count} portions}}'**
  String commonPortionsCount(int count);

  /// Localized label for fractional or decimal portion counts.
  ///
  /// In en, this message translates to:
  /// **'{amount} portions'**
  String commonPortionsDecimal(String amount);

  /// Mass measurement dimension label.
  ///
  /// In en, this message translates to:
  /// **'Weight (g / kg)'**
  String get dimensionMass;

  /// Volume measurement dimension label.
  ///
  /// In en, this message translates to:
  /// **'Volume (ml / l)'**
  String get dimensionVolume;

  /// Piece count measurement dimension label.
  ///
  /// In en, this message translates to:
  /// **'Count (pc / dozen)'**
  String get dimensionCount;

  /// Localized abbreviation for gram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitGram;

  /// Localized abbreviation for kilogram.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKilogram;

  /// Localized abbreviation for millilitre.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMillilitre;

  /// Localized abbreviation for centilitre.
  ///
  /// In en, this message translates to:
  /// **'cl'**
  String get unitCentilitre;

  /// Localized abbreviation for decilitre.
  ///
  /// In en, this message translates to:
  /// **'dl'**
  String get unitDecilitre;

  /// Localized abbreviation for litre.
  ///
  /// In en, this message translates to:
  /// **'l'**
  String get unitLitre;

  /// Localized abbreviation for single piece.
  ///
  /// In en, this message translates to:
  /// **'pc'**
  String get unitPiece;

  /// Localized abbreviation for dozen.
  ///
  /// In en, this message translates to:
  /// **'dz'**
  String get unitDozen;

  /// Costing strategy that uses the latest purchase price.
  ///
  /// In en, this message translates to:
  /// **'Last price paid'**
  String get costingMethodLastPrice;

  /// Costing strategy that averages cost across all purchases.
  ///
  /// In en, this message translates to:
  /// **'Weighted average'**
  String get costingMethodWeightedAverage;

  /// Validation message when a required name field is blank.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get validationNameRequired;

  /// Validation message when ingredient yield is outside (0, 100].
  ///
  /// In en, this message translates to:
  /// **'Yield must be greater than 0% and at most 100%.'**
  String get validationYieldOutOfRange;

  /// Validation message when recipe portions are below 1.
  ///
  /// In en, this message translates to:
  /// **'Portions must be at least 1.'**
  String get validationPortionsTooSmall;

  /// Validation message when a purchase or recipe has no lines.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line.'**
  String get validationLinesRequired;

  /// Validation message when a line quantity or pack count is <= 0.
  ///
  /// In en, this message translates to:
  /// **'Quantities must be greater than zero.'**
  String get validationQuantityNotPositive;

  /// Validation message when a price is negative.
  ///
  /// In en, this message translates to:
  /// **'Prices must not be negative.'**
  String get validationPriceNegative;

  /// Validation message when a line references no valid ingredient.
  ///
  /// In en, this message translates to:
  /// **'Choose an ingredient for every line.'**
  String get validationUnknownIngredient;

  /// Validation message when a line unit conflicts with the ingredient dimension.
  ///
  /// In en, this message translates to:
  /// **'Selected unit does not match the ingredient measurement type (set density or weight/piece to convert).'**
  String get validationUnitDimensionMismatch;

  /// Validation message when ingredient density or average weight per piece is <= 0.
  ///
  /// In en, this message translates to:
  /// **'Density and weight per piece must be greater than zero.'**
  String get validationConversionFactorNotPositive;

  /// Validation message when a percentage is invalid.
  ///
  /// In en, this message translates to:
  /// **'Percentage is outside the allowed range.'**
  String get validationPercentageOutOfRange;

  /// Validation message when money currency mismatches workspace.
  ///
  /// In en, this message translates to:
  /// **'Currency does not match the workspace currency.'**
  String get validationCurrencyMismatch;

  /// Validation message when currency code is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 3-letter ISO currency code (e.g. EUR).'**
  String get validationCurrencyInvalid;

  /// Validation message when numeric text cannot be parsed.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number.'**
  String get validationInvalidNumber;

  /// Error shown when trying to update a missing record.
  ///
  /// In en, this message translates to:
  /// **'This item could not be found.'**
  String get validationNotFound;

  /// Error shown when deleting an ingredient still referenced by recipes.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete: still used in recipes ({recipes}). Remove it there first.'**
  String validationIngredientInUseRecipes(String recipes);

  /// Error shown when deleting an ingredient still referenced by purchases.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cannot delete: still used in 1 purchase. Remove it there first.} other{Cannot delete: still used in {count} purchases. Remove it there first.}}'**
  String validationIngredientInUsePurchases(int count);

  /// Error shown when deleting an ingredient still referenced by both recipes and purchases.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cannot delete: still used in recipes ({recipes}) and 1 purchase. Remove it there first.} other{Cannot delete: still used in recipes ({recipes}) and {count} purchases. Remove it there first.}}'**
  String validationIngredientInUseBoth(String recipes, int count);

  /// Title of the ingredients screen.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredientsTitle;

  /// Inline explanation at the top of the Ingredients screen.
  ///
  /// In en, this message translates to:
  /// **'Optional pantry catalog — ingredients are also created automatically when you add a recipe. Set a direct price here, or record receipts in Purchases to track kitchen stock.'**
  String get ingredientsHintBanner;

  /// Button to open the create ingredient dialog.
  ///
  /// In en, this message translates to:
  /// **'New ingredient'**
  String get ingredientsAddButton;

  /// Empty state heading on the ingredients screen.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet'**
  String get ingredientsEmptyTitle;

  /// Empty state explanation on the ingredients screen.
  ///
  /// In en, this message translates to:
  /// **'Ingredients are the items you cook with (no prices here). Add them with their usable yield % after trimming, then record what you bought and paid in Purchases.'**
  String get ingredientsEmptyBody;

  /// Dialog title for creating an ingredient.
  ///
  /// In en, this message translates to:
  /// **'New ingredient'**
  String get ingredientsFormNewTitle;

  /// Dialog title for editing an ingredient.
  ///
  /// In en, this message translates to:
  /// **'Edit ingredient'**
  String get ingredientsFormEditTitle;

  /// Label for ingredient name field.
  ///
  /// In en, this message translates to:
  /// **'Ingredient name'**
  String get ingredientsNameLabel;

  /// Label for ingredient category field.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get ingredientsCategoryLabel;

  /// Label for ingredient measurement dimension selector.
  ///
  /// In en, this message translates to:
  /// **'Measured by'**
  String get ingredientsDimensionLabel;

  /// Label for ingredient yield percentage field.
  ///
  /// In en, this message translates to:
  /// **'Usable yield (%)'**
  String get ingredientsYieldLabel;

  /// Field label when entering usable yield as a quantity in the preselected unit.
  ///
  /// In en, this message translates to:
  /// **'Usable amount ({unit})'**
  String ingredientsYieldAmountLabel(String unit);

  /// Live conversion helper showing the equivalent yield percentage for a usable amount.
  ///
  /// In en, this message translates to:
  /// **'{usable} usable out of {total} (= {percent})'**
  String ingredientsYieldAmountHelper(
    String usable,
    String total,
    String percent,
  );

  /// Helper text prompting for a usable amount not exceeding the original quantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a usable amount up to {total}.'**
  String ingredientsYieldAmountRangeHelper(String total);

  /// Validation error shown when the entered usable amount exceeds the original quantity or is non-positive.
  ///
  /// In en, this message translates to:
  /// **'Usable amount must be greater than 0 and at most {total}.'**
  String ingredientsYieldAmountExceedsError(String total);

  /// Optional direct price per unit on an ingredient.
  ///
  /// In en, this message translates to:
  /// **'Price ({currency}, optional)'**
  String ingredientsDirectPriceLabel(String currency);

  /// Expandable section label hiding optional advanced fields in the ingredient form.
  ///
  /// In en, this message translates to:
  /// **'Advanced options (waste %, category, unit conversions)'**
  String get ingredientsAdvancedToggle;

  /// Subheading for density and weight-per-piece fields in the ingredient form.
  ///
  /// In en, this message translates to:
  /// **'Unit conversions (optional)'**
  String get ingredientsConversionsHeading;

  /// Input label for ingredient density in grams per millilitre.
  ///
  /// In en, this message translates to:
  /// **'Density (g/ml)'**
  String get ingredientsDensityLabel;

  /// Helper explaining ingredient density conversion.
  ///
  /// In en, this message translates to:
  /// **'Lets you mix g/kg and ml/l (e.g. olive oil 0.91).'**
  String get ingredientsDensityHelper;

  /// Input label for ingredient average weight per piece in grams.
  ///
  /// In en, this message translates to:
  /// **'Weight per piece (g/pc)'**
  String get ingredientsGramsPerPieceLabel;

  /// Helper explaining weight-per-piece conversion.
  ///
  /// In en, this message translates to:
  /// **'Lets you mix pc/dz and g/kg (e.g. egg 60).'**
  String get ingredientsGramsPerPieceHelper;

  /// Short pill displaying an ingredient's density in g/ml.
  ///
  /// In en, this message translates to:
  /// **'{value} g/ml'**
  String ingredientsDensityBadge(String value);

  /// Short pill displaying an ingredient's average weight per piece in grams.
  ///
  /// In en, this message translates to:
  /// **'{value} g/pc'**
  String ingredientsPieceWeightBadge(String value);

  /// Shows supplier names where an ingredient has been purchased.
  ///
  /// In en, this message translates to:
  /// **'Bought from: {suppliers}'**
  String ingredientsSuppliersLabel(String suppliers);

  /// Placeholder text inside the ingredients search bar.
  ///
  /// In en, this message translates to:
  /// **'Search by name, category or supplier…'**
  String get ingredientsSearchHint;

  /// Tooltip for clearing the search text field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get ingredientsSearchClearTooltip;

  /// Dropdown label for filtering ingredients by category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get ingredientsFilterCategoryLabel;

  /// Option matching ingredients from every category.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get ingredientsFilterAllCategories;

  /// Dropdown label for filtering ingredients by supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get ingredientsFilterSupplierLabel;

  /// Option matching ingredients from every supplier.
  ///
  /// In en, this message translates to:
  /// **'All suppliers'**
  String get ingredientsFilterAllSuppliers;

  /// Button resetting search text, category, and supplier filters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get ingredientsFilterClearAll;

  /// Count of ingredients visible after filtering.
  ///
  /// In en, this message translates to:
  /// **'{shown, plural, =1{Showing 1 of {total} ingredients} other{Showing {shown} of {total} ingredients}}'**
  String ingredientsFilterResultsCount(int shown, int total);

  /// Heading shown when active search/filters match zero ingredients.
  ///
  /// In en, this message translates to:
  /// **'No matching ingredients'**
  String get ingredientsFilterEmptyTitle;

  /// Explanation shown when active search/filters match zero ingredients.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search text, category, or supplier filter.'**
  String get ingredientsFilterEmptyBody;

  /// Short badge showing ingredient yield percentage.
  ///
  /// In en, this message translates to:
  /// **'Yield {percent}'**
  String ingredientsYieldBadge(String percent);

  /// Shows edible-portion stock on hand for an ingredient.
  ///
  /// In en, this message translates to:
  /// **'Usable stock: {quantity}'**
  String ingredientsStockLabel(String quantity);

  /// Shows edible-portion unit cost per display unit.
  ///
  /// In en, this message translates to:
  /// **'Usable cost: {price}/{unit}'**
  String ingredientsEpCostLabel(String price, String unit);

  /// Shows both paid price and trim-adjusted usable cost when yield is below 100%.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid}/{unit} → Usable {usable}/{unit} (÷ {yield})'**
  String ingredientsPaidToUsableCostLabel(
    String paid,
    String usable,
    String unit,
    String yield,
  );

  /// Title of the purchases screen.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists & purchases'**
  String get purchasesTitle;

  /// Inline explanation at the top of the Purchases screen.
  ///
  /// In en, this message translates to:
  /// **'This is where prices and stock live. Enter what you bought and paid on each trip — Scandaglio computes every ingredient\'s unit cost and updates how many plates your stock can make.'**
  String get purchasesHintBanner;

  /// Button to create a new purchase / shopping list.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get purchasesAddButton;

  /// Empty state heading on purchases screen.
  ///
  /// In en, this message translates to:
  /// **'No purchases recorded'**
  String get purchasesEmptyTitle;

  /// Empty state description on purchases screen.
  ///
  /// In en, this message translates to:
  /// **'Enter your grocery receipts or supplier deliveries with pack sizes and prices here. Recipes automatically use these prices and quantities.'**
  String get purchasesEmptyBody;

  /// Dialog title for creating a purchase.
  ///
  /// In en, this message translates to:
  /// **'New shopping list'**
  String get purchasesFormNewTitle;

  /// Dialog title for editing a purchase.
  ///
  /// In en, this message translates to:
  /// **'Edit shopping list'**
  String get purchasesFormEditTitle;

  /// Label for supplier name input.
  ///
  /// In en, this message translates to:
  /// **'Supplier / store (optional)'**
  String get purchasesSupplierLabel;

  /// Label for purchase date picker.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get purchasesDateLabel;

  /// Label for purchase note input.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get purchasesNoteLabel;

  /// Section heading for purchase lines.
  ///
  /// In en, this message translates to:
  /// **'Bought items'**
  String get purchasesLinesHeading;

  /// Button to add a line to a purchase.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get purchasesAddLine;

  /// Button inside purchase form to create a missing ingredient inline.
  ///
  /// In en, this message translates to:
  /// **'Create ingredient'**
  String get purchasesNewIngredientInline;

  /// Dropdown label for selecting an ingredient in a purchase line.
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get purchasesIngredientLabel;

  /// Label for number of packs bought.
  ///
  /// In en, this message translates to:
  /// **'Packs (qty)'**
  String get purchasesPackCountLabel;

  /// Label for size of each pack in the selected unit (e.g. Pack size (ml)).
  ///
  /// In en, this message translates to:
  /// **'Pack size ({unit})'**
  String purchasesPackSizeLabel(String unit);

  /// Label for unit dropdown.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get purchasesUnitLabel;

  /// Label for total price paid on a purchase line.
  ///
  /// In en, this message translates to:
  /// **'Line total ({currency})'**
  String purchasesTotalPriceLabel(String currency);

  /// Live paid unit cost preview inside purchase line editor.
  ///
  /// In en, this message translates to:
  /// **'{price}/{unit} paid'**
  String purchasesUnitCostPreview(String price, String unit);

  /// Fallback display title when a purchase has no supplier name.
  ///
  /// In en, this message translates to:
  /// **'Grocery run'**
  String get purchasesDefaultSupplier;

  /// Count of line items on a purchase.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String purchasesLineCount(int count);

  /// Label for total amount of a shopping list.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get purchasesTotalLabel;

  /// Title of the recipes screen.
  ///
  /// In en, this message translates to:
  /// **'Recipes & plate costing'**
  String get recipesTitle;

  /// Inline explanation at the top of the Recipes screen.
  ///
  /// In en, this message translates to:
  /// **'Calculate food cost right here: create a dish, type ingredients with their prices, and get instant plate cost, food cost %, and suggested menu price. Purchases & stock are optional.'**
  String get recipesHintBanner;

  /// Button to create a new recipe.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get recipesAddButton;

  /// Empty state title on the recipes screen.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get recipesEmptyTitle;

  /// Empty state body on the recipes screen.
  ///
  /// In en, this message translates to:
  /// **'Create a recipe for 1 portion or a whole batch to see exact food cost per plate, suggested menu prices, profit per plate, and how many portions your stock can make.'**
  String get recipesEmptyBody;

  /// Dialog title for creating a recipe.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get recipesFormNewTitle;

  /// Dialog title for editing a recipe.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get recipesFormEditTitle;

  /// Label for recipe name field.
  ///
  /// In en, this message translates to:
  /// **'Recipe name'**
  String get recipesNameLabel;

  /// Label for number of portions a recipe yields.
  ///
  /// In en, this message translates to:
  /// **'Portions yielded'**
  String get recipesPortionsLabel;

  /// Label for recipe-specific Q-factor override.
  ///
  /// In en, this message translates to:
  /// **'Q-factor % (blank = default {defaultPercent})'**
  String recipesQFactorLabel(String defaultPercent);

  /// Label for recipe menu price field.
  ///
  /// In en, this message translates to:
  /// **'Menu price incl. VAT ({currency}, optional)'**
  String recipesMenuPriceLabel(String currency);

  /// Label for recipe notes field.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get recipesNotesLabel;

  /// Section heading for recipe ingredient lines.
  ///
  /// In en, this message translates to:
  /// **'Ingredients (usable / cleaned amounts)'**
  String get recipesLinesHeading;

  /// Button to add a line to a recipe.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get recipesAddLine;

  /// Label for ingredient quantity on a recipe line.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get recipesQuantityLabel;

  /// Autocomplete field label allowing selecting an existing ingredient or typing a new name.
  ///
  /// In en, this message translates to:
  /// **'Ingredient (pick or type new)'**
  String get recipesIngredientNameLabel;

  /// Inline ingredient unit price input in the recipe calculator.
  ///
  /// In en, this message translates to:
  /// **'Price ({currency})'**
  String recipesUnitPriceLabel(String currency);

  /// Amount label next to a price (e.g. Price 3 · For 250 · Unit ml).
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get recipesPriceForLabel;

  /// Heading for the live calculated cost summary inside the recipe editor.
  ///
  /// In en, this message translates to:
  /// **'Live food cost preview'**
  String get recipesLiveSummaryTitle;

  /// Label for live suggested menu price at the target food cost percentage.
  ///
  /// In en, this message translates to:
  /// **'Suggested menu ({target})'**
  String recipesSuggestedMenuLabel(String target);

  /// Collapsed advanced options toggle in the recipe calculator.
  ///
  /// In en, this message translates to:
  /// **'More options (Q-factor %, notes)'**
  String get recipesMoreOptionsLabel;

  /// Helper explaining inline ingredient creation inside the recipe calculator.
  ///
  /// In en, this message translates to:
  /// **'Type any ingredient name and price — new ingredients are added to your pantry automatically.'**
  String get recipesAutoCreateHint;

  /// KPI label for plate food cost.
  ///
  /// In en, this message translates to:
  /// **'Cost / plate'**
  String get recipesCardCostPerPlate;

  /// KPI label for menu selling price.
  ///
  /// In en, this message translates to:
  /// **'Menu price'**
  String get recipesCardMenuPrice;

  /// KPI label for food cost percentage.
  ///
  /// In en, this message translates to:
  /// **'Food cost'**
  String get recipesCardFoodCost;

  /// KPI label for net profit per plate before overhead.
  ///
  /// In en, this message translates to:
  /// **'Profit / plate'**
  String get recipesCardProfit;

  /// KPI label for max portions producible from stock.
  ///
  /// In en, this message translates to:
  /// **'Stock allows'**
  String get recipesCardMaxPortions;

  /// Banner shown when at least one ingredient in a recipe lacks a purchase price.
  ///
  /// In en, this message translates to:
  /// **'Some ingredients have no purchase yet — add them in Purchases so the plate cost is complete.'**
  String get recipesUnpricedWarning;

  /// Fallback when navigating to an unknown recipe id.
  ///
  /// In en, this message translates to:
  /// **'Recipe not found.'**
  String get recipesDetailNotFound;

  /// First tab in recipe detail: cost breakdown and portion scaling.
  ///
  /// In en, this message translates to:
  /// **'Cost & scaling'**
  String get recipesTabCosting;

  /// Second tab in recipe detail: price suggestion and profit analysis.
  ///
  /// In en, this message translates to:
  /// **'Pricing & profit'**
  String get recipesTabPricing;

  /// Third tab in recipe detail: max portions, limiting ingredient, leftovers.
  ///
  /// In en, this message translates to:
  /// **'Stock & leftovers'**
  String get recipesTabProduction;

  /// Heading for the portion scaler control.
  ///
  /// In en, this message translates to:
  /// **'Scale recipe'**
  String get costingScaleHeading;

  /// Input label for target portions when scaling a recipe.
  ///
  /// In en, this message translates to:
  /// **'Target portions'**
  String get costingScalePortionsLabel;

  /// Subtitle showing how many portions the recipe is defined for.
  ///
  /// In en, this message translates to:
  /// **'Base recipe: {portions}'**
  String costingBaseYieldLabel(String portions);

  /// Row label for ingredient subtotal before Q-factor.
  ///
  /// In en, this message translates to:
  /// **'Ingredients subtotal'**
  String get costingSubtotalLabel;

  /// Concise KPI tile label for recipe Q-factor percentage (details live in the adjacent help icon).
  ///
  /// In en, this message translates to:
  /// **'Q-factor ({percent})'**
  String costingQFactorTileLabel(String percent);

  /// Row label for Q-factor seasoning/oil allowance.
  ///
  /// In en, this message translates to:
  /// **'Q-factor ({percent} — salt, oil, spices)'**
  String costingQFactorRowLabel(String percent);

  /// Row label for total cost of the scaled or base batch.
  ///
  /// In en, this message translates to:
  /// **'Total for {portions}'**
  String costingBatchTotalLabel(String portions);

  /// Badge highlighting the most expensive ingredient line(s) in a recipe.
  ///
  /// In en, this message translates to:
  /// **'Top cost'**
  String get costingTopDriverBadge;

  /// Dialog title when tapping a single ingredient line inside the Cost & scaling tab.
  ///
  /// In en, this message translates to:
  /// **'Edit ingredient & price'**
  String get costingEditLineTitle;

  /// Tooltip and semantic label on a tappable ingredient row in the Cost & scaling breakdown.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String costingEditLineTooltip(String name);

  /// Info caption shown when editing the price of an ingredient that has purchase receipts.
  ///
  /// In en, this message translates to:
  /// **'Changing the price also updates this ingredient\'s latest purchase cost (stock stays unchanged).'**
  String get costingEditLinePurchasePriceNote;

  /// Helper shown under quantity in the single-ingredient editor when the recipe base yield is more than 1 portion.
  ///
  /// In en, this message translates to:
  /// **'Dose is for the base recipe ({portions}).'**
  String costingEditLineBaseYieldHint(String portions);

  /// Tooltip and semantic label on the tappable recipe title in the recipe detail AppBar.
  ///
  /// In en, this message translates to:
  /// **'Rename recipe'**
  String get recipesRenameTooltip;

  /// Tooltip and semantic label on the tappable Q-factor KPI tile in Cost & scaling.
  ///
  /// In en, this message translates to:
  /// **'Edit Q-factor for this recipe'**
  String get costingEditQFactorTooltip;

  /// Helper shown inside the inline recipe Q-factor override bar.
  ///
  /// In en, this message translates to:
  /// **'Override the default ({defaultPercent}) for this recipe, or leave blank to use the default.'**
  String costingQFactorSubtitle(String defaultPercent);

  /// Tooltip and semantic label on the tappable Base recipe portions badge in Cost & scaling.
  ///
  /// In en, this message translates to:
  /// **'Edit base portions'**
  String get costingEditBasePortionsTooltip;

  /// Section title for inline kitchen notes on the Cost & scaling tab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get costingNotesHeading;

  /// Placeholder text shown inside the Notes card when a recipe has no notes yet.
  ///
  /// In en, this message translates to:
  /// **'Add kitchen notes (prep steps, plating, reminders…)'**
  String get costingNotesEmptyHint;

  /// Line share of subtotal cost.
  ///
  /// In en, this message translates to:
  /// **'{percent} of cost'**
  String costingShareLabel(String percent);

  /// Live per-line cost formula shown under each recipe ingredient.
  ///
  /// In en, this message translates to:
  /// **'{qty} × {price}/{unit} usable'**
  String costingLineFormula(String qty, String price, String unit);

  /// Live per-line cost formula showing cross-dimension unit conversion alongside the usable unit cost.
  ///
  /// In en, this message translates to:
  /// **'{qty} (= {converted}) × {price}/{unit} usable'**
  String costingLineConvertedFormula(
    String qty,
    String converted,
    String price,
    String unit,
  );

  /// Short header label displayed at the top of live formula blocks.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get formulaBlockLabel;

  /// Short label introducing worked formula examples on the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get guideExampleLabel;

  /// Multi-line live formula showing how plate cost is computed.
  ///
  /// In en, this message translates to:
  /// **'Batch total  = {subtotal} + {qFactorPercent} Q-factor ({qFactorAmount})\nCost / plate = Batch total ÷ {portions} = **{perPortion}**'**
  String costingFormulaSummary(
    String subtotal,
    String qFactorPercent,
    String qFactorAmount,
    String portions,
    String perPortion,
  );

  /// Card title for price suggestion calculator.
  ///
  /// In en, this message translates to:
  /// **'Suggest a selling price'**
  String get pricingSuggesterTitle;

  /// Button to apply or revert to the workspace default percentage.
  ///
  /// In en, this message translates to:
  /// **'Use default ({defaultPercent})'**
  String pricingRecipeTargetReset(String defaultPercent);

  /// Price suggester mode adding a chosen percentage on top of plate cost.
  ///
  /// In en, this message translates to:
  /// **'Add % on cost'**
  String get pricingModeAddPercent;

  /// Price suggester mode setting ingredient cost as a target percentage of net price.
  ///
  /// In en, this message translates to:
  /// **'Target food cost %'**
  String get pricingModeFoodCost;

  /// Input label when suggesting a price by adding % on top of cost.
  ///
  /// In en, this message translates to:
  /// **'% added on top of cost (e.g. 200)'**
  String get pricingAddPercentInputLabel;

  /// Input label when suggesting a price from target food cost %.
  ///
  /// In en, this message translates to:
  /// **'Target food cost % of net price (e.g. 28)'**
  String get pricingFoodCostInputLabel;

  /// Label for suggested selling price before VAT.
  ///
  /// In en, this message translates to:
  /// **'Net price (before VAT)'**
  String get pricingSuggestedNet;

  /// Label for suggested selling price including VAT.
  ///
  /// In en, this message translates to:
  /// **'Menu price (incl. {vat} VAT)'**
  String pricingSuggestedGross(String vat);

  /// Multi-line live formula for Add % on cost price suggestion.
  ///
  /// In en, this message translates to:
  /// **'Net price  = {cost} × (1 + {percent}) = **{net}**\nMenu price = {net} × (1 + {vat} VAT) = **{gross}**'**
  String pricingFormulaAddPercent(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  );

  /// Multi-line live formula for Target food cost % price suggestion.
  ///
  /// In en, this message translates to:
  /// **'Net price  = {cost} ÷ {percent} = **{net}**\nMenu price = {net} × (1 + {vat} VAT) = **{gross}**'**
  String pricingFormulaFoodCost(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  );

  /// Button to save the suggested gross price onto the recipe.
  ///
  /// In en, this message translates to:
  /// **'Use as menu price'**
  String get pricingUseAsMenuPrice;

  /// Card title for analyzing a menu price.
  ///
  /// In en, this message translates to:
  /// **'Analyze your menu price'**
  String get pricingAnalyzerTitle;

  /// Title of the unified interconnected menu price and food cost % calculator card.
  ///
  /// In en, this message translates to:
  /// **'Menu price & food cost'**
  String get pricingCalculatorTitle;

  /// Helper text explaining that menu price and food cost % are linked bidirectionally.
  ///
  /// In en, this message translates to:
  /// **'Adjust either the menu price or the food cost % — the other updates live.'**
  String get pricingCalculatorSubtitle;

  /// Input field label for adjusting the dish food cost percentage.
  ///
  /// In en, this message translates to:
  /// **'Food cost (%)'**
  String get pricingFoodCostFieldLabel;

  /// Tooltip on the bidirectional link icon between Menu price and Food cost %.
  ///
  /// In en, this message translates to:
  /// **'Menu price and food cost % stay linked live'**
  String get pricingLinkedTooltip;

  /// Input field for testing or saving a menu selling price.
  ///
  /// In en, this message translates to:
  /// **'Menu price incl. VAT ({currency})'**
  String pricingMenuPriceInputLabel(Object currency);

  /// Button to persist the analyzed menu price on the recipe.
  ///
  /// In en, this message translates to:
  /// **'Save menu price'**
  String get pricingSaveMenuPrice;

  /// Snackbar confirming recipe menu price was saved.
  ///
  /// In en, this message translates to:
  /// **'Menu price updated.'**
  String get pricingMenuPriceSaved;

  /// Label for net price after removing VAT.
  ///
  /// In en, this message translates to:
  /// **'Net price (before VAT)'**
  String get pricingNetPriceLabel;

  /// Label for VAT amount inside the menu price.
  ///
  /// In en, this message translates to:
  /// **'VAT ({percent})'**
  String pricingVatAmountLabel(String percent);

  /// Label for computed food cost %.
  ///
  /// In en, this message translates to:
  /// **'Food cost %'**
  String get pricingFoodCostLabel;

  /// Label for computed percentage added on top of plate cost.
  ///
  /// In en, this message translates to:
  /// **'Added % on cost'**
  String get pricingMarkupLabel;

  /// Label for net selling price minus plate cost.
  ///
  /// In en, this message translates to:
  /// **'Profit / plate'**
  String get pricingGrossProfitLabel;

  /// Multi-line live formula explaining how profit and food cost % are computed from menu price.
  ///
  /// In en, this message translates to:
  /// **'Net price    = {gross} ÷ (1 + {vat} VAT) = **{net}**\nProfit/plate = {net} − {cost} = **{profit}**\nFood cost %  = {cost} ÷ {net}'**
  String pricingFormulaAnalyze(
    String gross,
    String vat,
    String net,
    String cost,
    String profit,
  );

  /// Alert when actual food cost % exceeds workspace target.
  ///
  /// In en, this message translates to:
  /// **'Above your {target} food cost target.'**
  String pricingOverTargetWarning(String target);

  /// Confirmation when actual food cost % is at or below target.
  ///
  /// In en, this message translates to:
  /// **'Within your {target} food cost target.'**
  String pricingWithinTarget(String target);

  /// Heading for production capability card.
  ///
  /// In en, this message translates to:
  /// **'Maximum portions from stock'**
  String get productionSummaryTitle;

  /// Multi-line formula summary shown on the Stock & leftovers tab.
  ///
  /// In en, this message translates to:
  /// **'Usable stock = Bought × Yield %\nMax portions = lowest (Usable stock ÷ Needed / portion)\nLeftover     = Usable stock − (Portions × Needed / portion)'**
  String get productionFormulaSummary;

  /// Badge marking the ingredient that runs out first.
  ///
  /// In en, this message translates to:
  /// **'Runs out first'**
  String get productionLimitingLabel;

  /// Heading for interactive leftover planner.
  ///
  /// In en, this message translates to:
  /// **'Plan production & leftovers'**
  String get productionPlanHeading;

  /// Input field for choosing how many portions to simulate.
  ///
  /// In en, this message translates to:
  /// **'Portions to make'**
  String get productionPlanPortionsLabel;

  /// Quick button to set planned portions to maximum available.
  ///
  /// In en, this message translates to:
  /// **'Max ({count})'**
  String productionSetToMax(int count);

  /// Label for available edible-portion stock.
  ///
  /// In en, this message translates to:
  /// **'Usable stock'**
  String get productionAvailableColumn;

  /// Label for required edible-portion quantity.
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get productionNeededColumn;

  /// Label for remaining edible-portion quantity after production.
  ///
  /// In en, this message translates to:
  /// **'Leftover'**
  String get productionLeftoverColumn;

  /// Badge showing how much more of an ingredient is needed when stock is insufficient.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}'**
  String productionShortageBadge(String amount);

  /// Shows how many portions a single ingredient's stock covers.
  ///
  /// In en, this message translates to:
  /// **'Covers {amount}'**
  String productionAllowsLabel(String amount);

  /// Title of the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Workspace settings'**
  String get settingsTitle;

  /// Inline explanation at the top of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Defaults used across formulas: VAT is added to suggested menu prices and removed from menu prices before counting profit; Q-factor covers unmeasured salt, oil, and spices.'**
  String get settingsHintBanner;

  /// Label for workspace name field.
  ///
  /// In en, this message translates to:
  /// **'Restaurant / workspace name'**
  String get settingsWorkspaceNameLabel;

  /// Label for workspace currency input.
  ///
  /// In en, this message translates to:
  /// **'Currency (ISO code, e.g. EUR)'**
  String get settingsCurrencyLabel;

  /// Label for workspace VAT rate field.
  ///
  /// In en, this message translates to:
  /// **'Default VAT / IVA (%)'**
  String get settingsVatLabel;

  /// Label for workspace target food cost % field.
  ///
  /// In en, this message translates to:
  /// **'Target food cost (%)'**
  String get settingsTargetFoodCostLabel;

  /// Label for workspace default Q-factor % field.
  ///
  /// In en, this message translates to:
  /// **'Default Q-factor (%)'**
  String get settingsDefaultQFactorLabel;

  /// Popup heading explaining VAT / IVA.
  ///
  /// In en, this message translates to:
  /// **'VAT / Sales tax'**
  String get helpVatTitle;

  /// Concise popup explanation of how VAT / IVA works in Scandaglio.
  ///
  /// In en, this message translates to:
  /// **'Sales tax included in menu prices (e.g. 10% for Italian restaurant food). Scandaglio adds VAT when suggesting a menu price and removes it before calculating net revenue, profit, and food cost %.'**
  String get helpVatBody;

  /// Accessible label for the question-mark help button next to VAT.
  ///
  /// In en, this message translates to:
  /// **'Explain VAT'**
  String get helpVatTooltip;

  /// Popup heading explaining Q-factor.
  ///
  /// In en, this message translates to:
  /// **'Q-factor (seasoning buffer)'**
  String get helpQFactorTitle;

  /// Concise popup explanation of what Q-factor is and when to use 0%.
  ///
  /// In en, this message translates to:
  /// **'Small percentage buffer (typically 2–5%) added on top of weighed ingredients to cover unmeasured staples like salt, pepper, cooking oil, or herbs. Set to 0% if you weigh everything directly.'**
  String get helpQFactorBody;

  /// Accessible label for the question-mark help button next to Q-factor.
  ///
  /// In en, this message translates to:
  /// **'Explain Q-factor'**
  String get helpQFactorTooltip;

  /// Popup heading explaining the difference between base recipe portions and target scaling portions.
  ///
  /// In en, this message translates to:
  /// **'Base vs. target portions'**
  String get helpPortionScalingTitle;

  /// Concise popup explanation of how base recipe portions and target portions work together.
  ///
  /// In en, this message translates to:
  /// **'Base recipe is how many portions your saved ingredient quantities make (e.g. a tray of lasagna = 8, or a single plate = 1) — it defines Cost / plate.\n\nTarget portions temporarily scales the ingredient list and batch total for prep (e.g. 25 plates for service) without changing your saved recipe.'**
  String get helpPortionScalingBody;

  /// Accessible label for the question-mark help button on Target portions.
  ///
  /// In en, this message translates to:
  /// **'Explain base and target portions'**
  String get helpPortionScalingTooltip;

  /// Popup heading explaining usable trim yield.
  ///
  /// In en, this message translates to:
  /// **'Usable yield'**
  String get helpUsableYieldTitle;

  /// Concise popup explanation of usable yield %, unit mode, and how trim loss affects usable unit cost.
  ///
  /// In en, this message translates to:
  /// **'100% = no waste, 90% = 10% trim loss (e.g. rind, bones, or peel removed).\n\nEnter the usable share as % or switch to the unit (e.g. g) to type how much remains after cleaning. Lower yield increases the usable cost per unit (e.g. €18/kg at 90% → €20/kg usable).'**
  String get helpUsableYieldBody;

  /// Accessible label for the question-mark help button inside the Usable yield field.
  ///
  /// In en, this message translates to:
  /// **'Explain usable yield'**
  String get helpUsableYieldTooltip;

  /// Popup heading explaining Packs vs Pack size in Purchases.
  ///
  /// In en, this message translates to:
  /// **'Packs × Pack size'**
  String get helpPurchasePacksTitle;

  /// Concise popup explanation distinguishing pack count from pack size with a worked example.
  ///
  /// In en, this message translates to:
  /// **'Packs (qty) is how many cartons, bottles, or bags you bought (e.g. 5).\n\nPack size is the amount inside each pack in the selected unit (e.g. 250 ml each).\n\nExample: 5 × 250 ml = 1.25 l total. Line total is what you paid for all 5 packs combined.'**
  String get helpPurchasePacksBody;

  /// Accessible label for the question-mark help button inside Pack size.
  ///
  /// In en, this message translates to:
  /// **'Explain packs and pack size'**
  String get helpPurchasePacksTooltip;

  /// Label for selecting last price vs weighted average.
  ///
  /// In en, this message translates to:
  /// **'Ingredient costing method'**
  String get settingsCostingMethodLabel;

  /// Snackbar shown after saving workspace settings.
  ///
  /// In en, this message translates to:
  /// **'Workspace settings saved.'**
  String get settingsSaved;

  /// Section title for theme and language settings.
  ///
  /// In en, this message translates to:
  /// **'Appearance & language'**
  String get settingsAppearanceHeading;

  /// Section title for workspace costing defaults.
  ///
  /// In en, this message translates to:
  /// **'Restaurant defaults'**
  String get settingsKitchenHeading;

  /// Label for Light / Dark / System theme selector.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// Follow OS light/dark theme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme mode option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme mode option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Tooltip for the quick theme switcher button.
  ///
  /// In en, this message translates to:
  /// **'Switch light or dark theme'**
  String get themeToggleTooltip;

  /// Label for language selector.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// English language option.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Italian language option.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// Tooltip for the quick language toggle.
  ///
  /// In en, this message translates to:
  /// **'Switch language (English / Italiano)'**
  String get languageSwitchTooltip;

  /// Compact step 1 label on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'1. Pantry'**
  String get onboardingStepPantry;

  /// Subtitle for step 1 on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'Items & trim yield %'**
  String get onboardingStepPantrySub;

  /// Compact step 2 label on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'2. Purchases'**
  String get onboardingStepPurchases;

  /// Subtitle for step 2 on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'Receipts, prices & stock'**
  String get onboardingStepPurchasesSub;

  /// Compact step 3 label on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'3. Recipes'**
  String get onboardingStepRecipes;

  /// Subtitle for step 3 on empty state workflow strip.
  ///
  /// In en, this message translates to:
  /// **'Plate cost, profit & leftovers'**
  String get onboardingStepRecipesSub;

  /// Title of the How it works / Formulas reference screen.
  ///
  /// In en, this message translates to:
  /// **'How Scandaglio works'**
  String get guideTitle;

  /// Heading for the step-by-step workflow card on the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'How Scandaglio fits together'**
  String get guideWorkflowHeading;

  /// Title of the Mermaid workflow diagram card on the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'How data connects'**
  String get guideDiagramTitle;

  /// Helper subtitle above the workflow graph explaining multi-entry and live adjustments.
  ///
  /// In en, this message translates to:
  /// **'Start from any point and adjust anytime — every edit recalculates plate cost, profit, and stock live. Tap any card to jump straight in.'**
  String get guideDiagramSubtitle;

  /// Legend chip explaining bidirectional arrows in the workflow graph.
  ///
  /// In en, this message translates to:
  /// **'Two-way live sync'**
  String get guideDiagramLegendBidirectional;

  /// Legend chip explaining dashed optional arrows in the workflow graph.
  ///
  /// In en, this message translates to:
  /// **'Optional entry'**
  String get guideDiagramLegendOptional;

  /// Legend chip explaining that workflow graph cards can be tapped to navigate.
  ///
  /// In en, this message translates to:
  /// **'Tap any card to open'**
  String get guideDiagramLegendInteractive;

  /// Accessibility label announced for tappable nodes in the workflow graph.
  ///
  /// In en, this message translates to:
  /// **'Open {section}'**
  String guideDiagramOpenNodeSemantics(String section);

  /// Toggle button to display the raw Mermaid (.mmd) diagram source.
  ///
  /// In en, this message translates to:
  /// **'Show .mmd'**
  String get guideShowMermaidSource;

  /// Toggle button to hide the raw Mermaid (.mmd) diagram source.
  ///
  /// In en, this message translates to:
  /// **'Hide .mmd'**
  String get guideHideMermaidSource;

  /// Title of the visual menu price breakdown bar chart on the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Where a menu price goes (Carbonara example)'**
  String get guideChartTitle;

  /// Subtitle of the visual menu price breakdown chart.
  ///
  /// In en, this message translates to:
  /// **'Menu price: €12.00 incl. 10% VAT'**
  String get guideChartSubtitle;

  /// Legend entry for the plate cost share of a €12 menu price.
  ///
  /// In en, this message translates to:
  /// **'Plate cost €2.04 (17%)'**
  String get guideChartCostSegment;

  /// Legend entry for the VAT share of a €12 menu price.
  ///
  /// In en, this message translates to:
  /// **'VAT 10% €1.09 (9%)'**
  String get guideChartVatSegment;

  /// Legend entry for the profit share of a €12 menu price.
  ///
  /// In en, this message translates to:
  /// **'Profit €8.87 (74%)'**
  String get guideChartProfitSegment;

  /// Workflow area title for Recipes on Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Recipes — live food cost hub'**
  String get guideStep1Title;

  /// Workflow area body explaining Recipes as the central editable hub.
  ///
  /// In en, this message translates to:
  /// **'Start straight here or come back anytime to edit dishes, doses, and direct prices. New ingredients are saved to your pantry automatically, and updates flow straight to pricing and stock.'**
  String get guideStep1Body;

  /// Workflow area title for AI recipe drafts on Guide screen.
  ///
  /// In en, this message translates to:
  /// **'AI draft — jump-start a recipe in seconds'**
  String get guideAreaAiTitle;

  /// Workflow area body explaining AI draft entry into Recipes.
  ///
  /// In en, this message translates to:
  /// **'Describe a dish in plain words to pre-fill ingredients, quantities, and estimated prices right in the Recipe editor — then adjust every number before saving.'**
  String get guideAreaAiBody;

  /// Workflow area title for Pricing & profit on Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Pricing & profit — tune targets & menu prices'**
  String get guideStep2Title;

  /// Workflow area body explaining bidirectional Pricing & profit adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjust a recipe\'s target food cost % or apply a suggested menu price incl. VAT anytime to save it back to the dish and inspect live profit per plate.'**
  String get guideStep2Body;

  /// Workflow area title for Ingredients catalog on Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Ingredients — reusable pantry, prices & trim yield'**
  String get guideStep3Title;

  /// Workflow area body explaining Ingredients entry and live adjustments.
  ///
  /// In en, this message translates to:
  /// **'Start by building your pantry or refine items auto-saved from recipes. Updating a direct price, trim waste %, or unit conversion recalculates every recipe that uses it.'**
  String get guideStep3Body;

  /// Workflow area title for Purchases & Stock on Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Purchases — receipts, supplier costs & kitchen stock'**
  String get guideStep4Title;

  /// Workflow area body explaining Purchases entry and live stock updates.
  ///
  /// In en, this message translates to:
  /// **'Log grocery receipts or supplier deliveries before or after creating recipes (creating missing ingredients inline). Purchases update unit costs and unlock max plates, what runs out first, and leftovers.'**
  String get guideStep4Body;

  /// Short tax symbol used inside mathematical formulas (VAT in English, IVA in Italian).
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get mathTaxSymbol;

  /// Plain explanation for symbol P in the paid unit price formula.
  ///
  /// In en, this message translates to:
  /// **'Total amount paid for the item on your receipt'**
  String get mathSymPaidTotal;

  /// Plain explanation for symbol Q in the paid unit price formula.
  ///
  /// In en, this message translates to:
  /// **'Total quantity bought (in g, ml, or pieces)'**
  String get mathSymBoughtQty;

  /// Plain explanation for symbol c_paid.
  ///
  /// In en, this message translates to:
  /// **'Price paid per base unit before trimming'**
  String get mathSymPaidUnitCost;

  /// Plain explanation for symbol y (yield).
  ///
  /// In en, this message translates to:
  /// **'Usable share left after peeling or trimming (e.g. 90% = 0.90)'**
  String get mathSymYield;

  /// Plain explanation for symbol q_i.
  ///
  /// In en, this message translates to:
  /// **'Cleaned, usable amount of each ingredient in the recipe'**
  String get mathSymLineQty;

  /// Plain explanation for symbol c_i.
  ///
  /// In en, this message translates to:
  /// **'Usable cost per unit of each ingredient'**
  String get mathSymLineUnitCost;

  /// Plain explanation for symbol k (seasoning/Q-factor buffer).
  ///
  /// In en, this message translates to:
  /// **'Small % buffer for unmeasured salt, oil & spices (Q-factor, e.g. 3% = 0.03)'**
  String get mathSymSeasoningBuffer;

  /// Plain explanation for symbol N.
  ///
  /// In en, this message translates to:
  /// **'Number of portions the recipe makes'**
  String get mathSymPortions;

  /// Plain explanation for symbol C.
  ///
  /// In en, this message translates to:
  /// **'Total ingredient cost of one plate'**
  String get mathSymPlateCost;

  /// Plain explanation for symbol m.
  ///
  /// In en, this message translates to:
  /// **'Percentage added on top of plate cost (e.g. +200% = 2.00)'**
  String get mathSymMarkup;

  /// Plain explanation for symbol FC.
  ///
  /// In en, this message translates to:
  /// **'Desired food cost share of the ex-VAT price (e.g. 28% = 0.28)'**
  String get mathSymTargetFc;

  /// Plain explanation for symbol VAT.
  ///
  /// In en, this message translates to:
  /// **'Sales tax rate added to menu prices (e.g. 10% = 0.10)'**
  String get mathSymVat;

  /// Plain explanation for symbol P_menu.
  ///
  /// In en, this message translates to:
  /// **'Selling price shown on the menu (VAT included)'**
  String get mathSymMenuPrice;

  /// Plain explanation for symbol P_net.
  ///
  /// In en, this message translates to:
  /// **'Revenue you actually keep per plate after removing VAT'**
  String get mathSymNetPrice;

  /// Plain explanation for symbol Π.
  ///
  /// In en, this message translates to:
  /// **'Gross profit left per plate (before staff, rent & utilities)'**
  String get mathSymProfit;

  /// Plain explanation for symbol S_i.
  ///
  /// In en, this message translates to:
  /// **'Usable stock currently available for each ingredient'**
  String get mathSymStock;

  /// Plain explanation for symbol q_i in stock planning.
  ///
  /// In en, this message translates to:
  /// **'Usable amount of each ingredient needed for 1 plate'**
  String get mathSymDosePerPlate;

  /// Plain explanation for symbol N_max.
  ///
  /// In en, this message translates to:
  /// **'Highest number of whole plates your stock can make (rounded down)'**
  String get mathSymMaxPlates;

  /// Plain explanation for symbol R_i.
  ///
  /// In en, this message translates to:
  /// **'Remaining usable stock after preparing N plates'**
  String get mathSymLeftover;

  /// Short caption introducing the markup pricing equation.
  ///
  /// In en, this message translates to:
  /// **'Option 1 — Adding a % on top of cost'**
  String get mathOptionMarkupLabel;

  /// Short caption introducing the target food cost pricing equation.
  ///
  /// In en, this message translates to:
  /// **'Option 2 — Targeting a food cost %'**
  String get mathOptionFoodCostLabel;

  /// Short caption introducing the VAT-inclusive gross menu price equation.
  ///
  /// In en, this message translates to:
  /// **'Menu price with tax included'**
  String get mathOptionGrossLabel;

  /// Heading for the Formulas reference card on the Guide screen.
  ///
  /// In en, this message translates to:
  /// **'Formulas used everywhere'**
  String get guideFormulasHeading;

  /// Formula name for AP unit price.
  ///
  /// In en, this message translates to:
  /// **'Paid unit price (from Purchases)'**
  String get guideFormulaPaidUnitTitle;

  /// Formula expression for paid unit price.
  ///
  /// In en, this message translates to:
  /// **'Paid unit price = Line total ÷ Total bought'**
  String get guideFormulaPaidUnitExpr;

  /// Worked example for paid unit price.
  ///
  /// In en, this message translates to:
  /// **'6 × 1 l Milk for **€12.00** → €12.00 ÷ 6 l = **€2.00 / l**'**
  String get guideFormulaPaidUnitExample;

  /// Formula name for yield-adjusted usable unit cost.
  ///
  /// In en, this message translates to:
  /// **'Usable (edible) unit cost (trim adjustment)'**
  String get guideFormulaUsableUnitTitle;

  /// Formula expression for usable unit cost.
  ///
  /// In en, this message translates to:
  /// **'Usable unit cost = Paid unit price ÷ Yield %'**
  String get guideFormulaUsableUnitExpr;

  /// Worked example for yield adjustment.
  ///
  /// In en, this message translates to:
  /// **'Guanciale at **€18.00/kg** with **90% yield** (10% rind removed) → €18.00 ÷ 0.90 = **€20.00 / kg usable**'**
  String get guideFormulaUsableUnitExample;

  /// Formula name for plate cost.
  ///
  /// In en, this message translates to:
  /// **'Cost per plate'**
  String get guideFormulaPlateCostTitle;

  /// Multi-line formula expression for plate cost.
  ///
  /// In en, this message translates to:
  /// **'Subtotal     = Sum of (Usable qty × Usable unit cost)\nBatch total  = Subtotal × (1 + Q-factor %)\nCost / plate = Batch total ÷ Portions'**
  String get guideFormulaPlateCostExpr;

  /// Worked example for plate cost.
  ///
  /// In en, this message translates to:
  /// **'Carbonara: **€1.98** × 1.03 (3% Q-factor) ÷ 1 portion = **€2.04 / plate**'**
  String get guideFormulaPlateCostExample;

  /// Formula name for suggested menu price.
  ///
  /// In en, this message translates to:
  /// **'Suggested menu price'**
  String get guideFormulaSuggestPriceTitle;

  /// Multi-line formula expression for suggested price.
  ///
  /// In en, this message translates to:
  /// **'Add % on cost      → Net   = Plate cost × (1 + Added %)\nTarget food cost % → Net   = Plate cost ÷ Food cost %\nMenu price         → Gross = Net × (1 + VAT %)'**
  String get guideFormulaSuggestPriceExpr;

  /// Worked example for suggested price.
  ///
  /// In en, this message translates to:
  /// **'**€2.04** plate at **28%** food cost → **€7.28 net** × 1.10 (10% VAT) = **€8.01 menu**'**
  String get guideFormulaSuggestPriceExample;

  /// Formula name for analyzing a menu price.
  ///
  /// In en, this message translates to:
  /// **'Profit & food cost % from menu price'**
  String get guideFormulaProfitTitle;

  /// Multi-line formula expression for profit and food cost %.
  ///
  /// In en, this message translates to:
  /// **'Net price    = Menu price ÷ (1 + VAT %)\nProfit/plate = Net price − Plate cost\nFood cost %  = Plate cost ÷ Net price\nAdded %      = Profit ÷ Plate cost'**
  String get guideFormulaProfitExpr;

  /// Worked example for menu price analysis.
  ///
  /// In en, this message translates to:
  /// **'**€12.00** menu (10% VAT) → **€10.91 net** − €2.04 cost = **€8.87 profit** (**18.7%** food cost)'**
  String get guideFormulaProfitExample;

  /// Formula name for production planning and leftovers.
  ///
  /// In en, this message translates to:
  /// **'Portions from stock & leftovers'**
  String get guideFormulaStockTitle;

  /// Multi-line formula expression for stock and leftovers.
  ///
  /// In en, this message translates to:
  /// **'Usable stock = Bought × Yield %\nMax portions = lowest (Usable stock ÷ Needed / portion)\nLeftover     = Usable stock − (Portions × Needed / portion)'**
  String get guideFormulaStockExpr;

  /// Worked example for stock and leftovers.
  ///
  /// In en, this message translates to:
  /// **'1 kg Spaghetti (100 g/plate → **10**) caps Carbonara at **10 plates**; 900 g usable Guanciale − 400 g = **500 g leftover**'**
  String get guideFormulaStockExample;

  /// Sample ingredient name from DOMAIN.md worked example.
  ///
  /// In en, this message translates to:
  /// **'Spaghetti'**
  String get sampleSpaghetti;

  /// Sample ingredient name from DOMAIN.md worked example.
  ///
  /// In en, this message translates to:
  /// **'Guanciale'**
  String get sampleGuanciale;

  /// Sample ingredient name from DOMAIN.md worked example.
  ///
  /// In en, this message translates to:
  /// **'Pecorino Romano'**
  String get samplePecorino;

  /// Sample ingredient name from DOMAIN.md worked example.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get sampleEggs;

  /// Sample category name.
  ///
  /// In en, this message translates to:
  /// **'Pasta'**
  String get sampleCategoryPasta;

  /// Sample category name.
  ///
  /// In en, this message translates to:
  /// **'Cured meat'**
  String get sampleCategoryMeat;

  /// Sample category name.
  ///
  /// In en, this message translates to:
  /// **'Dairy & cheese'**
  String get sampleCategoryDairy;

  /// Sample category name.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get sampleCategoryEggs;

  /// Sample purchase supplier name.
  ///
  /// In en, this message translates to:
  /// **'Local Market'**
  String get sampleSupplier;

  /// Sample recipe name from DOMAIN.md worked example.
  ///
  /// In en, this message translates to:
  /// **'Spaghetti alla carbonara'**
  String get sampleRecipeName;

  /// Notes attached to the sample Carbonara recipe.
  ///
  /// In en, this message translates to:
  /// **'Worked example from DOMAIN.md (90% guanciale yield, 3% Q-factor, 10% IVA).'**
  String get sampleRecipeNotes;

  /// Heading for the Supabase account and multi-device sync card in Settings.
  ///
  /// In en, this message translates to:
  /// **'Account & cloud sync'**
  String get syncCardTitle;

  /// Short explanation of how cross-device Supabase sync works while staying offline-first.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the same account on Mac, iPhone, and Linux to keep recipes, ingredients, and purchases synced. Everything stays saved locally and works offline.'**
  String get syncCardSubtitle;

  /// Segmented button label for signing in to an existing account.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get syncModeSignIn;

  /// Segmented button label for registering a new account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get syncModeSignUp;

  /// Email text field label in the cloud account card.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get syncEmailLabel;

  /// Password text field label in the cloud account card.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get syncPasswordLabel;

  /// Tooltip and semantics label for revealing the password field.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get syncShowPasswordTooltip;

  /// Tooltip and semantics label for hiding the password field.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get syncHidePasswordTooltip;

  /// Submit button label for signing in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get syncSignInButton;

  /// Submit button label for creating a new account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get syncSignUpButton;

  /// Button label for signing out of the cloud account.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get syncSignOutButton;

  /// Button label to trigger an immediate bidirectional sync.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNowButton;

  /// Badge shown when the app is not connected to a cloud account.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncStatusSignedOut;

  /// Badge shown while synchronization is in progress.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStatusSyncing;

  /// Badge shown when local and cloud data are up to date.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// Badge shown when the last sync attempt could not reach the network.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get syncStatusOffline;

  /// Badge shown when the last sync attempt returned a remote error.
  ///
  /// In en, this message translates to:
  /// **'Sync issue'**
  String get syncStatusError;

  /// Line displaying the currently signed-in account email.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String syncSignedInAs(String email);

  /// Line displaying the localized timestamp of the last successful sync.
  ///
  /// In en, this message translates to:
  /// **'Last synced {timestamp}'**
  String syncLastSyncedAt(String timestamp);

  /// Line displayed when signed in before the first sync finishes.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNeverSynced;

  /// Reassuring banner shown when sync could not reach the server.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Changes are saved safely on this device and will sync automatically once back online.'**
  String get syncOfflineNotice;

  /// Banner shown when Supabase requires email verification before signing in.
  ///
  /// In en, this message translates to:
  /// **'Account created for {email}. Check your inbox to confirm your email, then sign in.'**
  String syncConfirmationRequired(String email);

  /// Snackbar shown after a manual sync completes successfully.
  ///
  /// In en, this message translates to:
  /// **'Workspace synced.'**
  String get syncCompletedSnack;

  /// Snackbar shown after signing out.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your local data stays on this device.'**
  String get syncSignedOutSnack;

  /// Calm notice displayed when the app was built without cloud sync environment variables.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is not enabled in this build. Your recipes, ingredients, and purchases stay saved locally on this device.'**
  String get syncNotEnabledNotice;

  /// Error shown when Supabase rejects login credentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get syncAuthInvalidCredentials;

  /// Error shown when a user tries to sign in before confirming their email.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email address from the link sent to your inbox before signing in.'**
  String get syncAuthEmailNotConfirmed;

  /// Error shown when signing up with an already-registered email.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get syncAuthUserAlreadyExists;

  /// Error shown when Supabase rejects a weak password.
  ///
  /// In en, this message translates to:
  /// **'Password is too short — use at least 6 characters.'**
  String get syncAuthWeakPassword;

  /// Error shown when a user tries to update their password to the same password.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your current one.'**
  String get syncAuthSamePassword;

  /// Error shown when the email format is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get syncAuthInvalidEmail;

  /// Error shown when Supabase rate-limits confirmation or password reset emails.
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute before requesting another email.'**
  String get syncAuthRateLimited;

  /// Error shown when authentication fails due to no internet connectivity.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach Supabase right now. Check your internet connection.'**
  String get syncAuthNetworkError;

  /// Error shown if authentication is attempted without a configured Supabase project.
  ///
  /// In en, this message translates to:
  /// **'Configure the Supabase connection first.'**
  String get syncAuthNotConfigured;

  /// Fallback error for unexpected authentication failures.
  ///
  /// In en, this message translates to:
  /// **'Could not complete authentication. Please try again.'**
  String get syncAuthUnknownError;

  /// Error message shown when a remote sync request fails.
  ///
  /// In en, this message translates to:
  /// **'Sync could not complete right now. Please try again in a moment.'**
  String get syncRemoteError;

  /// Validation error when email or password is left blank.
  ///
  /// In en, this message translates to:
  /// **'Enter both email and password.'**
  String get syncEmailPasswordRequired;

  /// Button below sign-in form opening the password reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get syncForgotPasswordButton;

  /// Title of the Forgot password dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get syncForgotPasswordDialogTitle;

  /// Explanation inside the Forgot password dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email and we\'ll send you a reset link. Open the link from your inbox to choose a new password, then return here to sign in.'**
  String get syncForgotPasswordDialogBody;

  /// Confirm button sending the password reset email.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get syncForgotPasswordSendButton;

  /// Notice shown after requesting a password reset email.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, a password reset link is on its way. Open it to set a new password, then sign in.'**
  String syncResetEmailSentNotice(String email);

  /// Button shown when signed in to update the account password.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get syncChangePasswordButton;

  /// Title of the Change password dialog.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get syncChangePasswordDialogTitle;

  /// Input label for the new password.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get syncNewPasswordLabel;

  /// Input label for confirming the new password.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get syncConfirmPasswordLabel;

  /// Validation error when new password and confirmation do not match.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get syncPasswordMismatchError;

  /// Snackbar shown after successfully changing the password.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get syncPasswordUpdatedSnack;

  /// Short single-word label for the Guide tab in the phone bottom navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get navGuideShort;

  /// Label for the font size multiplier setting inside Settings -> Appearance.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSizeLabel;

  /// Tooltip and accessibility label for the button that decreases font size.
  ///
  /// In en, this message translates to:
  /// **'Decrease text size'**
  String get settingsTextSizeDecreaseTooltip;

  /// Tooltip and accessibility label for the button that increases font size.
  ///
  /// In en, this message translates to:
  /// **'Increase text size'**
  String get settingsTextSizeIncreaseTooltip;

  /// Button label to reset text size multiplier back to 1.0x.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get settingsTextSizeReset;

  /// Sample dish title shown inside the live text size preview box.
  ///
  /// In en, this message translates to:
  /// **'Spaghetti alla carbonara'**
  String get settingsTextSizePreviewTitle;

  /// Sample cost summary line shown inside the live text size preview box.
  ///
  /// In en, this message translates to:
  /// **'Cost per plate €2.04 · Menu €12.00 · 18.7% food cost'**
  String get settingsTextSizePreviewSubtitle;

  /// Discreet single-line pill shown in the desktop sidebar when a newer GitHub release exists.
  ///
  /// In en, this message translates to:
  /// **'{version} available'**
  String updateSidebarPill(String version);

  /// Tooltip and semantics label for dismissing the discreet sidebar update indicator.
  ///
  /// In en, this message translates to:
  /// **'Dismiss update notice'**
  String get updateDismissTooltip;

  /// Accessibility label for the discreet update dot badge on the Settings navigation item.
  ///
  /// In en, this message translates to:
  /// **'Update {version} available'**
  String updateBadgeSemanticLabel(String version);

  /// Section card heading in Settings for version info and update actions.
  ///
  /// In en, this message translates to:
  /// **'App & updates'**
  String get updateCardTitle;

  /// Displays the currently running version tag inside Settings.
  ///
  /// In en, this message translates to:
  /// **'Installed version {version}'**
  String updateCurrentVersionLabel(String version);

  /// Status pill while checking GitHub Releases for updates.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updateStatusChecking;

  /// Status pill and button label while an in-app update is downloading or installing.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get updateStatusUpdating;

  /// Status pill when the running version matches or exceeds the latest release.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get updateStatusUpToDate;

  /// Status pill shown when a newer GitHub release is available.
  ///
  /// In en, this message translates to:
  /// **'{version} available'**
  String updateStatusAvailable(String version);

  /// Button label to manually check GitHub Releases for a newer version.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get updateCheckNowButton;

  /// Calm inline error shown only after a manual update check fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach GitHub right now. Try again when online.'**
  String get updateCheckFailedNotice;

  /// Short headline inside the Settings update card when a newer version is found.
  ///
  /// In en, this message translates to:
  /// **'Scandaglio {version} is ready'**
  String updateAvailableHeadline(String version);

  /// Primary button on desktop (macOS, Windows, Linux) that downloads and installs the update.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateActionMacos;

  /// Primary button on iOS that opens SideStore to update the app.
  ///
  /// In en, this message translates to:
  /// **'Open SideStore'**
  String get updateActionIos;

  /// Primary button on other platforms that opens the GitHub release page.
  ///
  /// In en, this message translates to:
  /// **'Open release'**
  String get updateActionOpenRelease;

  /// Secondary button to open the GitHub release page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get updateReleaseNotesButton;

  /// Short platform hint shown in Settings on macOS.
  ///
  /// In en, this message translates to:
  /// **'Downloads and installs the new macOS app automatically, then reopens Scandaglio without touching your local data.'**
  String get updateHintMacos;

  /// Short platform hint shown in Settings on Windows.
  ///
  /// In en, this message translates to:
  /// **'Downloads and installs the new Windows build automatically, then restarts Scandaglio without touching your local data.'**
  String get updateHintWindows;

  /// Short platform hint shown in Settings on iOS when an update is available.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi with the WireGuard SideStore VPN active, then open SideStore, pull down to refresh your source, and tap Update on Scandaglio.'**
  String get updateHintIos;

  /// Informational caption shown inside App & updates on iOS explaining the current Wi-Fi + WireGuard SideStore VPN requirement.
  ///
  /// In en, this message translates to:
  /// **'Note: for now, iOS can only be updated on Wi-Fi with the WireGuard SideStore VPN connected, from SideStore.'**
  String get updateIosRequirementsNote;

  /// Timestamp shown under Installed version when the last update check was under one minute ago.
  ///
  /// In en, this message translates to:
  /// **'Last checked: just now · {time}'**
  String updateLastCheckedJustNow(String time);

  /// Relative + clock timestamp shown when the last update check was 1–59 minutes ago.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Last checked: 1 min ago · {time}} other{Last checked: {minutes} min ago · {time}}}'**
  String updateLastCheckedMinutesAgo(int minutes, String time);

  /// Relative + clock timestamp shown when the last update check was 1–23 hours ago.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Last checked: 1 hour ago · {time}} other{Last checked: {hours} hours ago · {time}}}'**
  String updateLastCheckedHoursAgo(int hours, String time);

  /// Localized date and time shown when the last update check was 24+ hours ago.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {timestamp}'**
  String updateLastCheckedAt(String timestamp);

  /// Short platform hint shown in Settings on Linux.
  ///
  /// In en, this message translates to:
  /// **'Runs update-scandaglio with live progress to rebuild and reopen Scandaglio, or run the command below from any terminal.'**
  String get updateHintLinux;

  /// Fallback platform hint shown in Settings on other platforms.
  ///
  /// In en, this message translates to:
  /// **'Download the latest release from GitHub.'**
  String get updateHintGeneric;

  /// Progress label shown while starting the desktop update process.
  ///
  /// In en, this message translates to:
  /// **'Starting updater…'**
  String get updateStageStarting;

  /// Progress label shown while downloading the new release package or pulling git changes.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get updateStageDownloading;

  /// Progress label shown on Linux while compiling the updated release bundle.
  ///
  /// In en, this message translates to:
  /// **'Building updated app…'**
  String get updateStageBuilding;

  /// Progress label shown while mounting, extracting, or swapping the updated application.
  ///
  /// In en, this message translates to:
  /// **'Installing update…'**
  String get updateStageInstalling;

  /// Progress label shown right before the app closes and relaunches on the new version.
  ///
  /// In en, this message translates to:
  /// **'Restarting Scandaglio…'**
  String get updateStageRestarting;

  /// Compact downloaded size readout next to the update progress bar.
  ///
  /// In en, this message translates to:
  /// **'{receivedMb} / {totalMb} MB'**
  String updateBytesProgress(String receivedMb, String totalMb);

  /// Inline notice inside the update card when an automatic desktop update fails.
  ///
  /// In en, this message translates to:
  /// **'Automatic update did not finish. Try again or open the release page to install manually.'**
  String get updateFailedInlineNotice;

  /// Snackbar shown on desktop after the updater finishes staging and starts restarting.
  ///
  /// In en, this message translates to:
  /// **'Updating Scandaglio — the app will reopen once finished.'**
  String get updateMacosStartedSnack;

  /// Snackbar shown on desktop when the automatic installer falls back to opening the release page.
  ///
  /// In en, this message translates to:
  /// **'Automatic installer wasn\'t available — opened the GitHub release page instead.'**
  String get updateMacosFallbackSnack;

  /// Snackbar shown on iOS when sidestore:// couldn't open and Safari fallback opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open SideStore directly — opened the GitHub release page instead.'**
  String get updateIosFallbackSnack;

  /// Snackbar shown when neither the platform updater nor browser could open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t launch the updater or browser on this device.'**
  String get updateLaunchFailedSnack;

  /// Tooltip for the copy button beside the Linux update command.
  ///
  /// In en, this message translates to:
  /// **'Copy command'**
  String get updateCopyCommandTooltip;

  /// Snackbar shown after copying the Linux update command.
  ///
  /// In en, this message translates to:
  /// **'Update command copied to clipboard.'**
  String get updateCommandCopiedSnack;

  /// Button on the Recipes screen that opens the AI recipe draft assistant.
  ///
  /// In en, this message translates to:
  /// **'AI draft'**
  String get recipesAiDraftButton;

  /// Compact label for the AI recipe draft button on narrow phone screens.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get recipesAiShortButton;

  /// Settings card title for configuring the AI recipe assistant endpoint.
  ///
  /// In en, this message translates to:
  /// **'AI recipe assistant'**
  String get aiSettingsTitle;

  /// Helper description inside the AI recipe assistant settings card.
  ///
  /// In en, this message translates to:
  /// **'Scandaglio Cloud AI works automatically once you sign in (no API key needed). You can also switch to another cloud provider or local Ollama anytime.'**
  String get aiSettingsSubtitle;

  /// Dropdown label for choosing an AI provider preset.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get aiSettingsProviderLabel;

  /// Text field label for the OpenAI-compatible API base URL.
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible base URL'**
  String get aiSettingsBaseUrlLabel;

  /// Text field label for the AI model identifier.
  ///
  /// In en, this message translates to:
  /// **'Model ID'**
  String get aiSettingsModelLabel;

  /// Text field label when using Scandaglio's hosted Cloud AI endpoint.
  ///
  /// In en, this message translates to:
  /// **'Model override (optional — blank uses Scandaglio default)'**
  String get aiSettingsModelOptionalLabel;

  /// Text field label for a required provider API key.
  ///
  /// In en, this message translates to:
  /// **'API key (stored on this device only)'**
  String get aiSettingsApiKeyLabel;

  /// Text field label for an optional API key on custom endpoints.
  ///
  /// In en, this message translates to:
  /// **'API key (optional)'**
  String get aiSettingsApiKeyOptionalLabel;

  /// Tooltip for revealing the API key input.
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get aiSettingsShowKeyTooltip;

  /// Tooltip for obscuring the API key input.
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get aiSettingsHideKeyTooltip;

  /// Button to persist AI endpoint settings locally.
  ///
  /// In en, this message translates to:
  /// **'Save endpoint'**
  String get aiSettingsSaveButton;

  /// Button to test the configured AI endpoint.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get aiSettingsTestButton;

  /// Confirmation message shown when the AI connection test succeeds.
  ///
  /// In en, this message translates to:
  /// **'Connection succeeded — model responded and endpoint saved.'**
  String get aiSettingsTestOk;

  /// Snackbar shown after saving AI endpoint settings.
  ///
  /// In en, this message translates to:
  /// **'AI endpoint settings saved on this device.'**
  String get aiSettingsSavedSnack;

  /// Status pill when an AI endpoint is configured.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get aiStatusReady;

  /// Status pill after a successful connection test.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get aiStatusConnected;

  /// Status pill when built-in Scandaglio Cloud AI is selected while signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use'**
  String get aiStatusSignInRequired;

  /// Status pill when the AI endpoint still needs a key or URL.
  ///
  /// In en, this message translates to:
  /// **'Not set up'**
  String get aiStatusNotConfigured;

  /// Preset label for Scandaglio's built-in hosted AI endpoint requiring no user API key.
  ///
  /// In en, this message translates to:
  /// **'Scandaglio Cloud AI (built-in — no API key)'**
  String get aiProviderSupabase;

  /// Preset label for Google AI Studio OpenAI-compatible endpoint.
  ///
  /// In en, this message translates to:
  /// **'Google Gemini (free tier)'**
  String get aiProviderGemini;

  /// Preset label for Groq OpenAI-compatible endpoint.
  ///
  /// In en, this message translates to:
  /// **'Groq (fast free tier)'**
  String get aiProviderGroq;

  /// Preset label for OpenRouter unified API.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter (:free models)'**
  String get aiProviderOpenRouter;

  /// Preset label for Featherless.ai serverless HF catalog.
  ///
  /// In en, this message translates to:
  /// **'Featherless.ai'**
  String get aiProviderFeatherless;

  /// Preset label for Hugging Face Inference Providers router.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face Router'**
  String get aiProviderHuggingFace;

  /// Preset label for local or Tailscale Ollama.
  ///
  /// In en, this message translates to:
  /// **'Ollama (local / Tailscale)'**
  String get aiProviderOllama;

  /// Preset label for any arbitrary OpenAI-compatible base URL.
  ///
  /// In en, this message translates to:
  /// **'Custom OpenAI-compatible'**
  String get aiProviderCustom;

  /// Helper hint for Scandaglio's built-in Cloud AI preset.
  ///
  /// In en, this message translates to:
  /// **'Ready to use with your Scandaglio account — no API key needed on iPhone, Mac, or Linux. Leave Model override blank for the default model.'**
  String get aiHintSupabase;

  /// Helper hint for the Google Gemini preset.
  ///
  /// In en, this message translates to:
  /// **'Generous free tier via Google AI Studio (aistudio.google.com). Strong Italian & English recipes.'**
  String get aiHintGemini;

  /// Helper hint for the Groq preset.
  ///
  /// In en, this message translates to:
  /// **'Very fast free tier at console.groq.com — great for quick recipe iteration.'**
  String get aiHintGroq;

  /// Helper hint for the OpenRouter preset.
  ///
  /// In en, this message translates to:
  /// **'Test dozens of models with one key (openrouter.ai). Models ending in :free cost nothing.'**
  String get aiHintOpenRouter;

  /// Helper hint for the Featherless.ai preset.
  ///
  /// In en, this message translates to:
  /// **'Access 50,000+ Hugging Face checkpoints via api.featherless.ai/v1 — paste any HF model ID.'**
  String get aiHintFeatherless;

  /// Helper hint for the Hugging Face Router preset.
  ///
  /// In en, this message translates to:
  /// **'Use your HF token with :fastest or :cheapest suffix on router.huggingface.co/v1.'**
  String get aiHintHuggingFace;

  /// Helper hint for the Ollama preset.
  ///
  /// In en, this message translates to:
  /// **'100% free & private, no API key needed. Use http://127.0.0.1:11434/v1 locally or your Omarchy Tailscale IP from iPhone/Mac.'**
  String get aiHintOllama;

  /// Helper hint for the Custom preset.
  ///
  /// In en, this message translates to:
  /// **'Works with Cerebras, Mistral, LM Studio, DeepSeek, or any OpenAI /chat/completions endpoint.'**
  String get aiHintCustom;

  /// Title of the AI recipe drafting chat dialog.
  ///
  /// In en, this message translates to:
  /// **'AI recipe assistant'**
  String get aiChatTitle;

  /// Tooltip to clear the AI recipe chat conversation.
  ///
  /// In en, this message translates to:
  /// **'Start new chat'**
  String get aiChatClearTooltip;

  /// Tooltip to open Settings and switch AI provider/model.
  ///
  /// In en, this message translates to:
  /// **'Switch provider or model'**
  String get aiChatConfigureTooltip;

  /// Notice shown inside the AI chat dialog when built-in Scandaglio Cloud AI is active while signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Scandaglio account in Settings to use the AI recipe assistant.'**
  String get aiChatSignInBanner;

  /// Button opening Settings to sign in for built-in Cloud AI.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get aiChatSignInButton;

  /// Notice shown inside the AI chat dialog when no endpoint is configured yet.
  ///
  /// In en, this message translates to:
  /// **'AI recipe drafting requires an active Scandaglio Cloud connection.'**
  String get aiChatSetupBanner;

  /// Button opening Settings from the AI chat setup banner.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get aiChatOpenSettingsButton;

  /// Intro text shown in the AI recipe assistant before the first message.
  ///
  /// In en, this message translates to:
  /// **'Describe a dish, number of portions, or dietary tweak. Every AI draft opens in the normal Recipe Editor so you can fix quantities, swap prices, and save.'**
  String get aiChatEmptyBody;

  /// Label above quick starter prompt chips.
  ///
  /// In en, this message translates to:
  /// **'Try a prompt'**
  String get aiChatExamplesHeading;

  /// Quick starter prompt chip for Tiramisu.
  ///
  /// In en, this message translates to:
  /// **'Classic Tiramisu for 8 portions'**
  String get aiChatStarterTiramisu;

  /// Quick starter prompt chip for Risotto.
  ///
  /// In en, this message translates to:
  /// **'Porcini mushroom risotto for 1 portion'**
  String get aiChatStarterRisotto;

  /// Quick starter prompt chip for Smash burger.
  ///
  /// In en, this message translates to:
  /// **'Smash burger with fries for 1 portion'**
  String get aiChatStarterBurger;

  /// Input hint for the AI recipe chat prompt field.
  ///
  /// In en, this message translates to:
  /// **'Describe a dish or ask for a change…'**
  String get aiChatInputHint;

  /// Send button inside the AI recipe assistant.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiChatSendButton;

  /// Status indicator while waiting for the AI model response.
  ///
  /// In en, this message translates to:
  /// **'Drafting recipe…'**
  String get aiChatThinking;

  /// Compact portion count badge on an AI recipe preview card.
  ///
  /// In en, this message translates to:
  /// **'{portions} port.'**
  String aiDraftPortionsBadge(String portions);

  /// Button that opens an AI recipe draft pre-filled inside the editable Recipe Editor.
  ///
  /// In en, this message translates to:
  /// **'Edit & save recipe'**
  String get aiDraftEditAndSaveButton;

  /// Error when trying to use AI before configuring an endpoint.
  ///
  /// In en, this message translates to:
  /// **'AI recipe assistant is not available in offline-only builds.'**
  String get aiErrorNotConfigured;

  /// Error when Scandaglio Cloud AI is chosen while signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in under Settings → Account & cloud sync to use Scandaglio Cloud AI.'**
  String get aiErrorAuthRequired;

  /// Error when the AI provider returns 401 or 403.
  ///
  /// In en, this message translates to:
  /// **'The provider rejected the API key (HTTP 401/403). Double-check your key in Settings.'**
  String get aiErrorInvalidApiKey;

  /// Error when the AI provider returns 429.
  ///
  /// In en, this message translates to:
  /// **'Free-tier rate limit reached (HTTP 429). Wait a moment or switch to another model in Settings.'**
  String get aiErrorRateLimited;

  /// Error when the AI provider returns 404.
  ///
  /// In en, this message translates to:
  /// **'Model or endpoint URL not found (HTTP 404). Check the Model ID and base URL in Settings.'**
  String get aiErrorModelNotFound;

  /// Error on network timeout or refused connection.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the AI endpoint. Check your internet connection or make sure Ollama is running.'**
  String get aiErrorNetworkError;

  /// Error when the completion payload has no readable text.
  ///
  /// In en, this message translates to:
  /// **'The model returned an unexpected reply. Try again or switch to another model.'**
  String get aiErrorInvalidResponse;

  /// Fallback error for 5xx or unexpected upstream failures.
  ///
  /// In en, this message translates to:
  /// **'The AI provider returned an error. Try again in a moment or switch models in Settings.'**
  String get aiErrorServerError;

  /// Settings section card title for resetting local data and deleting the cloud account.
  ///
  /// In en, this message translates to:
  /// **'Data & account'**
  String get dataDangerCardTitle;

  /// Subsection heading for wiping local SQLite data on this device.
  ///
  /// In en, this message translates to:
  /// **'Reset local database'**
  String get dataResetLocalTitle;

  /// Explanation of what resetting the local database does.
  ///
  /// In en, this message translates to:
  /// **'Clears all recipes, purchases, and ingredients stored on this device and starts with an empty kitchen. Does not delete your cloud account.'**
  String get dataResetLocalDescription;

  /// Button opening the confirmation dialog to wipe the local SQLite database.
  ///
  /// In en, this message translates to:
  /// **'Reset local database'**
  String get dataResetLocalButton;

  /// Confirmation dialog title before wiping local SQLite data.
  ///
  /// In en, this message translates to:
  /// **'Reset local database?'**
  String get dataResetLocalDialogTitle;

  /// Confirmation dialog body warning before wiping local data.
  ///
  /// In en, this message translates to:
  /// **'All recipes, purchases, and ingredients saved on this device will be permanently removed, and you will be signed out locally if connected. Your cloud account stays untouched.'**
  String get dataResetLocalDialogBody;

  /// Destructive confirm button inside the local database reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset local data'**
  String get dataResetLocalConfirmButton;

  /// Snackbar shown after wiping the local database.
  ///
  /// In en, this message translates to:
  /// **'Local database cleared.'**
  String get dataResetLocalDoneSnack;

  /// Subsection heading for permanent Supabase account deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete cloud account'**
  String get dataDeleteAccountTitle;

  /// Explanation of permanent cloud account deletion.
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes your Scandaglio account ({email}) and all synced cloud data. This cannot be undone.'**
  String dataDeleteAccountDescription(String email);

  /// Button opening the permanent account deletion confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get dataDeleteAccountButton;

  /// Confirmation dialog title for permanent cloud account deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete account permanently?'**
  String get dataDeleteAccountDialogTitle;

  /// Confirmation dialog body requiring email entry before account deletion.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes {email} and all cloud workspaces owned by this account. Type your email address below to confirm.'**
  String dataDeleteAccountDialogBody(String email);

  /// Input field label where the user types their email to unlock account deletion.
  ///
  /// In en, this message translates to:
  /// **'Type your email to confirm'**
  String get dataDeleteAccountConfirmEmailLabel;

  /// Checkbox label allowing the user to also wipe local SQLite data when deleting their cloud account.
  ///
  /// In en, this message translates to:
  /// **'Also clear local database on this device'**
  String get dataDeleteAccountAlsoWipeLocal;

  /// Destructive confirm button that permanently deletes the cloud account.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get dataDeleteAccountConfirmButton;

  /// Snackbar shown when the cloud account is deleted while keeping local data.
  ///
  /// In en, this message translates to:
  /// **'Cloud account deleted. Your local copy stays on this device.'**
  String get dataDeleteAccountDoneSnack;

  /// Snackbar shown when both the cloud account and local database are deleted.
  ///
  /// In en, this message translates to:
  /// **'Cloud account and local database deleted.'**
  String get dataDeleteAccountAndLocalDoneSnack;

  /// Error shown if the server rejects the user's JWT during account deletion.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign out and sign back in, then try deleting your account again.'**
  String get dataDeleteAccountReauthError;

  /// Fallback error shown when account deletion fails.
  ///
  /// In en, this message translates to:
  /// **'Could not delete your account right now. Your local data was not touched — please try again.'**
  String get dataDeleteAccountFailedError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
