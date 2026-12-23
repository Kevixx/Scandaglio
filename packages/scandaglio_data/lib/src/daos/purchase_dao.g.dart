// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_dao.dart';

// ignore_for_file: type=lint
mixin _$PurchaseDaoMixin on DatabaseAccessor<ScandaglioDatabase> {
  $WorkspacesTableTable get workspacesTable => attachedDatabase.workspacesTable;
  $PurchasesTableTable get purchasesTable => attachedDatabase.purchasesTable;
  $IngredientsTableTable get ingredientsTable =>
      attachedDatabase.ingredientsTable;
  $PurchaseLinesTableTable get purchaseLinesTable =>
      attachedDatabase.purchaseLinesTable;
  PurchaseDaoManager get managers => PurchaseDaoManager(this);
}

class PurchaseDaoManager {
  final _$PurchaseDaoMixin _db;
  PurchaseDaoManager(this._db);
  $$WorkspacesTableTableTableManager get workspacesTable =>
      $$WorkspacesTableTableTableManager(
        _db.attachedDatabase,
        _db.workspacesTable,
      );
  $$PurchasesTableTableTableManager get purchasesTable =>
      $$PurchasesTableTableTableManager(
        _db.attachedDatabase,
        _db.purchasesTable,
      );
  $$IngredientsTableTableTableManager get ingredientsTable =>
      $$IngredientsTableTableTableManager(
        _db.attachedDatabase,
        _db.ingredientsTable,
      );
  $$PurchaseLinesTableTableTableManager get purchaseLinesTable =>
      $$PurchaseLinesTableTableTableManager(
        _db.attachedDatabase,
        _db.purchaseLinesTable,
      );
}
