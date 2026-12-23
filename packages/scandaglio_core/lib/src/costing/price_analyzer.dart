import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/costing/price_analysis.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Analyses a menu price against a plate cost (US-404, US-405). All
/// percentages are computed on the **net** (ex-VAT) price.
final class PriceAnalyzer {
  /// Creates the analyzer.
  const PriceAnalyzer();

  /// Analyses [menuPrice] (incl. VAT) for a plate costing [costPerPortion].
  Result<PriceAnalysis> analyze({
    required Money costPerPortion,
    required Money menuPrice,
    required Percentage vatRate,
  }) {
    if (!menuPrice.isPositive) {
      return const Err(ValidationFailure([ValidationCode.priceNegative]));
    }
    if (vatRate.isNegative) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    final net = menuPrice.dividedBy(Decimal.one + vatRate.fraction);
    final grossProfit = net - costPerPortion;
    return Ok(
      PriceAnalysis(
        gross: menuPrice,
        net: net,
        vatAmount: menuPrice - net,
        costPerPortion: costPerPortion,
        foodCost: Percentage.fromFraction(costPerPortion.ratioTo(net)),
        markup: costPerPortion.isZero
            ? null
            : Percentage.fromFraction(grossProfit.ratioTo(costPerPortion)),
        grossProfit: grossProfit,
      ),
    );
  }
}
