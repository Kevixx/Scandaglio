import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/money.dart';

/// A suggested selling price for one portion.
@immutable
final class PriceSuggestion {
  /// Creates a suggestion.
  const PriceSuggestion({required this.net, required this.gross});

  /// Price excluding VAT.
  final Money net;

  /// Menu price including VAT.
  final Money gross;
}
