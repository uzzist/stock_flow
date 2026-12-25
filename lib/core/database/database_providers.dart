import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'daos/categories_dao.dart';
import 'daos/inventory_transactions_dao.dart';
import 'daos/products_dao.dart';
import 'daos/suppliers_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'database_connection.dart';

/// Tests override this with an in-memory database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(openDatabaseConnection());
  ref.onDispose(database.close);
  return database;
});

final productsDaoProvider = Provider<ProductsDao>(
  (ref) => ref.watch(appDatabaseProvider).productsDao,
);

final categoriesDaoProvider = Provider<CategoriesDao>(
  (ref) => ref.watch(appDatabaseProvider).categoriesDao,
);

final suppliersDaoProvider = Provider<SuppliersDao>(
  (ref) => ref.watch(appDatabaseProvider).suppliersDao,
);

final inventoryTransactionsDaoProvider = Provider<InventoryTransactionsDao>(
  (ref) => ref.watch(appDatabaseProvider).inventoryTransactionsDao,
);

final syncQueueDaoProvider = Provider<SyncQueueDao>(
  (ref) => ref.watch(appDatabaseProvider).syncQueueDao,
);
