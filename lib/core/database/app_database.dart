import 'package:drift/drift.dart';

import 'app_database.steps.dart';
import 'daos/categories_dao.dart';
import 'daos/inventory_transactions_dao.dart';
import 'daos/products_dao.dart';
import 'daos/suppliers_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'stock_movement_type.dart';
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

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) =>
          m.addColumn(schema.products, schema.products.remoteUpdatedAt),
    ),
    beforeOpen: (_) async {
      // SQLite turns foreign keys off on every new connection.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
