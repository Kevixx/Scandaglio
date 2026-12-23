import 'package:scandaglio_core/src/recipes/recipe_reader.dart';
import 'package:scandaglio_core/src/recipes/recipe_writer.dart';

/// Full recipe persistence port, implemented by the data layer.
abstract interface class RecipeRepository
    implements RecipeReader, RecipeWriter {}
