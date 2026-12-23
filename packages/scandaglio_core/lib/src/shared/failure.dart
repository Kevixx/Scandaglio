import 'package:meta/meta.dart';
import 'package:scandaglio_core/src/shared/validation_code.dart';

/// Expected, user-facing failures. The UI maps them to localized messages.
@immutable
sealed class Failure {
  const Failure();
}

/// Input did not pass validation; [codes] lists every problem found.
final class ValidationFailure extends Failure {
  /// Creates a failure with the given validation [codes].
  const ValidationFailure(this.codes);

  /// All validation problems, in field order.
  final List<ValidationCode> codes;
}

/// The entity with [id] does not exist.
final class NotFoundFailure extends Failure {
  /// Creates a failure for the missing [id].
  const NotFoundFailure(this.id);

  /// Id that could not be found.
  final String id;
}

/// An ingredient cannot be deleted because recipes or shopping lists still
/// use it.
final class IngredientInUseFailure extends Failure {
  /// Creates the failure.
  const IngredientInUseFailure({
    required this.recipeNames,
    required this.purchaseCount,
  });

  /// Names of the recipes that use the ingredient.
  final List<String> recipeNames;

  /// How many shopping lists contain the ingredient.
  final int purchaseCount;
}
