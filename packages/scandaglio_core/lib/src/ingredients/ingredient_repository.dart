import 'package:scandaglio_core/src/ingredients/ingredient_reader.dart';
import 'package:scandaglio_core/src/ingredients/ingredient_writer.dart';

/// Full ingredient persistence port, implemented by the data layer.
abstract interface class IngredientRepository
    implements IngredientReader, IngredientWriter {}
