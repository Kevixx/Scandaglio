// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_dao.dart';

// ignore_for_file: type=lint
mixin _$RecipeDaoMixin on DatabaseAccessor<ScandaglioDatabase> {
  $WorkspacesTableTable get workspacesTable => attachedDatabase.workspacesTable;
  $RecipesTableTable get recipesTable => attachedDatabase.recipesTable;
  $IngredientsTableTable get ingredientsTable =>
      attachedDatabase.ingredientsTable;
  $RecipeLinesTableTable get recipeLinesTable =>
      attachedDatabase.recipeLinesTable;
  RecipeDaoManager get managers => RecipeDaoManager(this);
}

class RecipeDaoManager {
  final _$RecipeDaoMixin _db;
  RecipeDaoManager(this._db);
  $$WorkspacesTableTableTableManager get workspacesTable =>
      $$WorkspacesTableTableTableManager(
        _db.attachedDatabase,
        _db.workspacesTable,
      );
  $$RecipesTableTableTableManager get recipesTable =>
      $$RecipesTableTableTableManager(_db.attachedDatabase, _db.recipesTable);
  $$IngredientsTableTableTableManager get ingredientsTable =>
      $$IngredientsTableTableTableManager(
        _db.attachedDatabase,
        _db.ingredientsTable,
      );
  $$RecipeLinesTableTableTableManager get recipeLinesTable =>
      $$RecipeLinesTableTableTableManager(
        _db.attachedDatabase,
        _db.recipeLinesTable,
      );
}
