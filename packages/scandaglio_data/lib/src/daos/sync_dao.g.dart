// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_dao.dart';

// ignore_for_file: type=lint
mixin _$SyncDaoMixin on DatabaseAccessor<ScandaglioDatabase> {
  $SyncStateTableTable get syncStateTable => attachedDatabase.syncStateTable;
  $WorkspacesTableTable get workspacesTable => attachedDatabase.workspacesTable;
  $IngredientsTableTable get ingredientsTable =>
      attachedDatabase.ingredientsTable;
  $PurchasesTableTable get purchasesTable => attachedDatabase.purchasesTable;
  $PurchaseLinesTableTable get purchaseLinesTable =>
      attachedDatabase.purchaseLinesTable;
  $RecipesTableTable get recipesTable => attachedDatabase.recipesTable;
  $RecipeLinesTableTable get recipeLinesTable =>
      attachedDatabase.recipeLinesTable;
  SyncDaoManager get managers => SyncDaoManager(this);
}

class SyncDaoManager {
  final _$SyncDaoMixin _db;
  SyncDaoManager(this._db);
  $$SyncStateTableTableTableManager get syncStateTable =>
      $$SyncStateTableTableTableManager(
        _db.attachedDatabase,
        _db.syncStateTable,
      );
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
  $$PurchasesTableTableTableManager get purchasesTable =>
      $$PurchasesTableTableTableManager(
        _db.attachedDatabase,
        _db.purchasesTable,
      );
  $$PurchaseLinesTableTableTableManager get purchaseLinesTable =>
      $$PurchaseLinesTableTableTableManager(
        _db.attachedDatabase,
        _db.purchaseLinesTable,
      );
  $$RecipesTableTableTableManager get recipesTable =>
      $$RecipesTableTableTableManager(_db.attachedDatabase, _db.recipesTable);
  $$RecipeLinesTableTableTableManager get recipeLinesTable =>
      $$RecipeLinesTableTableTableManager(
        _db.attachedDatabase,
        _db.recipeLinesTable,
      );
}
