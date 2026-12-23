import 'package:decimal/decimal.dart';
import 'package:scandaglio_app/l10n/generated/app_localizations.dart';
import 'package:scandaglio_app/shared/formatters/quantity_formatter.dart';
import 'package:scandaglio_core/scandaglio_core.dart';

/// Translates locale-independent domain enums, failures and counts via
/// [AppLocalizations].
final class DomainLocalizer {
  const DomainLocalizer(this.l10n);

  final AppLocalizations l10n;

  String dimension(Dimension value) => switch (value) {
    Dimension.mass => l10n.dimensionMass,
    Dimension.volume => l10n.dimensionVolume,
    Dimension.count => l10n.dimensionCount,
  };

  String unit(Unit value) => switch (value) {
    Unit.gram => l10n.unitGram,
    Unit.kilogram => l10n.unitKilogram,
    Unit.millilitre => l10n.unitMillilitre,
    Unit.centilitre => l10n.unitCentilitre,
    Unit.decilitre => l10n.unitDecilitre,
    Unit.litre => l10n.unitLitre,
    Unit.piece => l10n.unitPiece,
    Unit.dozen => l10n.unitDozen,
  };

  String costingMethod(CostingMethod value) => switch (value) {
    CostingMethod.lastPrice => l10n.costingMethodLastPrice,
    CostingMethod.weightedAverage => l10n.costingMethodWeightedAverage,
  };

  String validationCode(ValidationCode code) => switch (code) {
    ValidationCode.nameRequired => l10n.validationNameRequired,
    ValidationCode.yieldOutOfRange => l10n.validationYieldOutOfRange,
    ValidationCode.portionsTooSmall => l10n.validationPortionsTooSmall,
    ValidationCode.linesRequired => l10n.validationLinesRequired,
    ValidationCode.quantityNotPositive => l10n.validationQuantityNotPositive,
    ValidationCode.priceNegative => l10n.validationPriceNegative,
    ValidationCode.unknownIngredient => l10n.validationUnknownIngredient,
    ValidationCode.unitDimensionMismatch =>
      l10n.validationUnitDimensionMismatch,
    ValidationCode.percentageOutOfRange => l10n.validationPercentageOutOfRange,
    ValidationCode.currencyMismatch => l10n.validationCurrencyMismatch,
    ValidationCode.currencyInvalid => l10n.validationCurrencyInvalid,
    ValidationCode.conversionFactorNotPositive =>
      l10n.validationConversionFactorNotPositive,
  };

  List<String> failureMessages(Failure failure) => switch (failure) {
    ValidationFailure(:final codes) => [
      for (final code in codes) validationCode(code),
    ],
    NotFoundFailure() => [l10n.validationNotFound],
    IngredientInUseFailure(:final recipeNames, :final purchaseCount) => [
      _ingredientInUseMessage(recipeNames, purchaseCount),
    ],
  };

  String _ingredientInUseMessage(List<String> recipeNames, int purchaseCount) {
    final names = recipeNames.join(', ');
    if (recipeNames.isNotEmpty && purchaseCount > 0) {
      return l10n.validationIngredientInUseBoth(names, purchaseCount);
    }
    if (recipeNames.isNotEmpty) {
      return l10n.validationIngredientInUseRecipes(names);
    }
    return l10n.validationIngredientInUsePurchases(purchaseCount);
  }

  String portions(Decimal count, String localeName) {
    if (count == count.truncate()) {
      return l10n.commonPortionsCount(count.toBigInt().toInt());
    }
    final formatted = QuantityFormatter(localeName, l10n).formatDecimal(count);
    return l10n.commonPortionsDecimal(formatted);
  }
}
