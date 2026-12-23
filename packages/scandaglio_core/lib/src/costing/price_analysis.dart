import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';
import 'package:scandaglio_core/src/shared/percentage.dart';

/// How profitable a plate is at a given menu price (US-404).
@immutable
final class PriceAnalysis {
  /// Creates an analysis.
  const PriceAnalysis({
    required this.gross,
    required this.net,
    required this.vatAmount,
    required this.costPerPortion,
    required this.foodCost,
    required this.grossProfit,
    this.markup,
  });

  /// Menu price including VAT.
  final Money gross;

  /// Price excluding VAT.
  final Money net;

  /// VAT part of [gross].
  final Money vatAmount;

  /// Plate cost.
  final Money costPerPortion;

  /// Ingredient share of the net price: `cost ÷ net`.
  final Percentage foodCost;

  /// Percentage added on top of cost: `(net − cost) ÷ cost`; `null` when the
  /// cost is zero.
  final Percentage? markup;

  /// Profit per plate before overhead: `net − cost`.
  final Money grossProfit;
}
