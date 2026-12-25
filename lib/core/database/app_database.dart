import 'package:drift/drift.dart';

import 'daos/categories_dao.dart';
import 'daos/inventory_transactions_dao.dart';
import 'daos/products_dao.dart';
import 'daos/suppliers_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'tables/categories.dart';
import 'tables/inventory_transactions.dart';
import 'tables/products.dart';
import 'tables/suppliers.dart';
import 'tables/sync_queue.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Products, Categories, Suppliers, InventoryTransactions, SyncQueue],
  daos: [
    ProductsDao,
    CategoriesDao,
    SuppliersDao,
    InventoryTransactionsDao,
    SyncQueueDao,
  ],
  include: {'tables/ledger_triggers.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// When changing the schema: bump this, add an `onUpgrade` step, and dump
  /// the new version into `drift_schemas/` (see that folder's v1 snapshot).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) async {
      // SQLite disables foreign keys by default on every new connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
