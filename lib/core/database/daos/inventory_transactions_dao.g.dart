// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_transactions_dao.dart';

// ignore_for_file: type=lint
mixin _$InventoryTransactionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $SuppliersTable get suppliers => attachedDatabase.suppliers;
  $ProductsTable get products => attachedDatabase.products;
  $InventoryTransactionsTable get inventoryTransactions =>
      attachedDatabase.inventoryTransactions;
  InventoryTransactionsDaoManager get managers =>
      InventoryTransactionsDaoManager(this);
}

class InventoryTransactionsDaoManager {
  final _$InventoryTransactionsDaoMixin _db;
  InventoryTransactionsDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db.attachedDatabase, _db.suppliers);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$InventoryTransactionsTableTableManager get inventoryTransactions =>
      $$InventoryTransactionsTableTableManager(
        _db.attachedDatabase,
        _db.inventoryTransactions,
      );
}
