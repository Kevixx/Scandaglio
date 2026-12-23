import 'package:decimal/decimal.dart';
import 'package:scandaglio_core/src/costing/price_suggestion.dart';
import 'package:scandaglio_core/src/shared/failure.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';
import 'package:scandaglio_core/src/shared/result.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Suggests selling prices from a plate cost (US-403, US-405):
///
/// ```text
/// net from added % on cost (markup) = cost × (1 + markup %)
/// net from target food cost %       = cost ÷ food cost %
/// gross (menu price, incl. VAT)     = net × (1 + VAT %)
/// ```
final class PriceSuggester {
  /// Creates the suggester.
  const PriceSuggester();

  /// Price that makes [costPerPortion] equal [targetFoodCost] of the net
  /// price. The target must be in (0 %, 100 %).
  Result<PriceSuggestion> fromTargetFoodCost({
    required Money costPerPortion,
    required Percentage targetFoodCost,
    required Percentage vatRate,
  }) {
    if (!targetFoodCost.isPositive || targetFoodCost >= Percentage.hundred) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    return _suggest(
      costPerPortion.dividedBy(targetFoodCost.fraction),
      vatRate,
    );
  }

  /// Price that adds [markup] on top of the plate cost. Markup must be ≥ 0 %.
  Result<PriceSuggestion> fromMarkup({
    required Money costPerPortion,
    required Percentage markup,
    required Percentage vatRate,
  }) {
    if (markup.isNegative) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    return _suggest(costPerPortion * (Decimal.one + markup.fraction), vatRate);
  }

  Result<PriceSuggestion> _suggest(Money net, Percentage vatRate) {
    if (vatRate.isNegative) {
      return const Err(
        ValidationFailure([ValidationCode.percentageOutOfRange]),
      );
    }
    return Ok(
      PriceSuggestion(
        net: net,
        gross: net * (Decimal.one + vatRate.fraction),
      ),
    );
  }
}
