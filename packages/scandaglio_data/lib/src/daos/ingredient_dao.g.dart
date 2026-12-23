// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ingredient_dao.dart';

// ignore_for_file: type=lint
mixin _$IngredientDaoMixin on DatabaseAccessor<ScandaglioDatabase> {
  $WorkspacesTableTable get workspacesTable => attachedDatabase.workspacesTable;
  $IngredientsTableTable get ingredientsTable =>
      attachedDatabase.ingredientsTable;
  IngredientDaoManager get managers => IngredientDaoManager(this);
}

class IngredientDaoManager {
  final _$IngredientDaoMixin _db;
  IngredientDaoManager(this._db);
  $$WorkspacesTableTableTableManager get workspacesTable =>
      $$WorkspacesTableTableTableManager(
        _db.attachedDatabase,
        _db.workspacesTable,
      );
  $$IngredientsTableTableTableManager get ingredientsTable =>
      $$IngredientsTableTableTableManager(
        _db.attachedDatabase,
        _db.ingredientsTable,
      );
}
