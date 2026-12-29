import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/database/app_database.dart';
import 'package:stock_flow/core/database/database_exceptions.dart';
import 'package:stock_flow/core/database/database_providers.dart';
import 'package:stock_flow/core/database/product_query.dart';
import 'package:stock_flow/core/database/stock_movement_type.dart';
import 'package:stock_flow/core/database/tables/sync_queue.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });
  tearDown(() => db.close());

  Future<int> addProduct(
    String name, {
    String? sku,
    int price = 100,
    int stock = 0,
    int? categoryId,
    int? supplierId,
    String? barcode,
  }) => db.productsDao.insertProduct(
    ProductsCompanion.insert(
      sku: sku ?? 'SKU-$name',
      name: name,
      priceMinor: price,
      stockQuantity: Value(stock),
      categoryId: Value(categoryId),
      supplierId: Value(supplierId),
      barcode: Value(barcode),
    ),
  );

  Future<List<String>> names({
    String search = '',
    int? categoryId,
    StockLevel? stockLevel,
    ProductSort sort = ProductSort.name,
  }) async {
    final rows = await db.productsDao
        .watchProducts(
          search: search,
          categoryId: categoryId,
          stockLevel: stockLevel,
          sort: sort,
        )
        .first;
    return [for (final row in rows) row.name];
  }

  group('products', () {
    test('search matches name or SKU and treats wildcards literally', () async {
      await addProduct('Blue Box', sku: 'A-1');
      await addProduct('100% Cotton', sku: 'B_2');

      expect(await names(search: 'blue'), ['Blue Box']);
      expect(await names(search: 'a-1'), ['Blue Box']);
      expect(await names(search: '%'), ['100% Cotton']);
      expect(await names(search: '_'), ['100% Cotton']);
    });

    test('finds a scanned code by exact barcode or SKU', () async {
      final upc = await addProduct('Upc', barcode: '036000291452');
      final ean = await addProduct('Ean', barcode: '0012345678905');
      final label = await addProduct('Label', sku: 'LBL-1');
      final gone = await addProduct('Gone', barcode: '999');
      await db.productsDao.softDelete(gone);

      Future<List<int>> find(String code) async => [
        for (final row in await db.productsDao.getByCode(code)) row.id,
      ];
      expect(await find('036000291452'), [upc]);
      expect(await find('0036000291452'), [upc]);
      expect(await find('012345678905'), [ean]);
      expect(await find('LBL-1'), [label]);
      expect(await find('3600029'), isEmpty);
      expect(await find('999'), isEmpty);
    });

    test('filters by category and stock level', () async {
      final category = await db.categoriesDao.upsertBySlug(
        slug: 'tools',
        name: 'Tools',
      );
      await addProduct('Out');
      await addProduct('Low', stock: 10, categoryId: category);
      await addProduct('Plenty', stock: 11);

      expect(await names(categoryId: category), ['Low']);
      expect(await names(stockLevel: StockLevel.out), ['Out']);
      expect(await names(stockLevel: StockLevel.low), ['Low']);
      expect(await names(stockLevel: StockLevel.inStock), ['Plenty']);
    });

    test('sorts by name ignoring case, and by price', () async {
      await addProduct('b', price: 1);
      await addProduct('A', price: 3);
      await addProduct('C', price: 2);

      expect(await names(), ['A', 'b', 'C']);
      expect(await names(sort: ProductSort.priceDescending), ['A', 'C', 'b']);
    });

    test(
      'watchById re-emits after an update, which cannot set stock',
      () async {
        final id = await addProduct('Old', stock: 5);
        final emissions = expectLater(
          db.productsDao.watchById(id).map((p) => (p?.name, p?.stockQuantity)),
          emitsInOrder([('Old', 5), ('New', 5)]),
        );
        await db.productsDao.getById(id);

        await db.productsDao.updateDetails(
          id,
          const ProductsCompanion(name: Value('New'), stockQuantity: Value(99)),
        );
        await emissions;
      },
    );

    test('soft delete hides the product and frees its SKU', () async {
      final id = await addProduct('Box', sku: 'X');
      await expectLater(addProduct('Copy', sku: 'X'), throwsA(anything));

      expect(await db.productsDao.softDelete(id), isTrue);
      expect(await db.productsDao.softDelete(id), isFalse);
      expect(await db.productsDao.getById(id), isNull);
      await addProduct('Replacement', sku: 'X');
      expect(await names(), ['Replacement']);
    });

    test('remote refresh keeps local stock and local deletions', () async {
      ProductsCompanion remote(int id, String name) => ProductsCompanion.insert(
        remoteId: Value(id),
        sku: 'R-$id',
        name: name,
        priceMinor: 999,
        stockQuantity: const Value(50),
      );
      await db.productsDao.upsertRemote([remote(1, 'One'), remote(2, 'Two')]);
      final [one, two] = await db.productsDao.watchProducts().first;
      await db.inventoryTransactionsDao.recordMovement(
        productId: one.id,
        type: StockMovementType.issue,
        quantityDelta: -20,
      );
      await db.productsDao.softDelete(two.id);

      await db.productsDao.upsertRemote([
        remote(1, 'One renamed'),
        remote(2, 'Two'),
      ]);

      final refreshed = (await db.productsDao.watchProducts().first).single;
      expect(refreshed.id, one.id);
      expect(refreshed.name, 'One renamed');
      expect(refreshed.stockQuantity, 30);
      expect(refreshed.createdAt, one.createdAt);
    });

    test('schema rejects negative prices and unknown categories', () async {
      await expectLater(addProduct('Bad', price: -1), throwsA(anything));
      await expectLater(addProduct('Bad', categoryId: 404), throwsA(anything));
    });
  });

  test('category upsert renames without changing the id', () async {
    final id = await db.categoriesDao.upsertBySlug(slug: 'a', name: 'Old');
    await db.categoriesDao.upsertBySlug(slug: 'b', name: 'Other');
    expect(await db.categoriesDao.upsertBySlug(slug: 'a', name: 'New'), id);
    expect((await db.categoriesDao.getBySlug('a'))?.name, 'New');
  });

  test('deleting a category or supplier keeps its products', () async {
    final category = await db.categoriesDao.upsertBySlug(slug: 'a', name: 'A');
    final supplier = await db.suppliersDao.insertSupplier(
      SuppliersCompanion.insert(name: 'Acme'),
    );
    final id = await addProduct(
      'Box',
      categoryId: category,
      supplierId: supplier,
    );

    expect(await db.categoriesDao.deleteCategory(category), isTrue);
    expect(await db.suppliersDao.deleteSupplier(supplier), isTrue);

    final product = await db.productsDao.getById(id);
    expect(product?.categoryId, isNull);
    expect(product?.supplierId, isNull);
  });

  group('stock ledger', () {
    test('movements update stock and record the running balance', () async {
      final id = await addProduct('Box');
      final dao = db.inventoryTransactionsDao;
      await dao.recordMovement(
        productId: id,
        type: StockMovementType.receive,
        quantityDelta: 10,
      );
      await dao.recordMovement(
        productId: id,
        type: StockMovementType.issue,
        quantityDelta: -4,
      );

      expect((await db.productsDao.getById(id))?.stockQuantity, 6);
      final ledger = await dao.watchMovements(productId: id).first;
      expect([for (final t in ledger) t.movement.stockAfter], [6, 10]);
    });

    test('a rejected movement changes nothing', () async {
      final id = await addProduct('Box', stock: 3);
      final dao = db.inventoryTransactionsDao;

      await expectLater(
        dao.recordMovement(
          productId: id,
          type: StockMovementType.issue,
          quantityDelta: -4,
        ),
        throwsA(isA<InsufficientStockException>()),
      );
      expect(
        () => dao.recordMovement(
          productId: id,
          type: StockMovementType.issue,
          quantityDelta: 4,
        ),
        throwsArgumentError,
      );
      await expectLater(
        dao.recordMovement(
          productId: 404,
          type: StockMovementType.receive,
          quantityDelta: 1,
        ),
        throwsA(isA<ProductNotFoundException>()),
      );

      expect((await db.productsDao.getById(id))?.stockQuantity, 3);
      expect(await dao.watchMovements().first, isEmpty);
    });

    test('entries cannot be edited or deleted', () async {
      final id = await addProduct('Box');
      await db.inventoryTransactionsDao.recordMovement(
        productId: id,
        type: StockMovementType.receive,
        quantityDelta: 1,
      );
      final appendOnly = throwsA(
        predicate((e) => '$e'.contains('append-only')),
      );

      await expectLater(
        db
            .update(db.inventoryTransactions)
            .write(const InventoryTransactionsCompanion(note: Value('edited'))),
        appendOnly,
      );
      await expectLater(db.delete(db.inventoryTransactions).go(), appendOnly);
    });
  });

  test('sync queue replays in order and tracks failures', () async {
    final dao = db.syncQueueDao;
    Future<int> enqueue(int entityId) => dao.enqueue(
      entityType: SyncEntityType.product,
      entityId: entityId,
      operation: SyncOperation.create,
      payload: '{}',
    );
    final first = await enqueue(1);
    final second = await enqueue(2);
    expect([for (final e in await dao.getPending()) e.id], [first, second]);

    await dao.markInProgress(first);
    await dao.markFailed(first, 'offline');
    expect([for (final e in await dao.getPending()) e.id], [second]);

    await dao.retryFailed();
    final retried = (await dao.getPending()).first;
    expect(retried.id, first);
    expect(retried.attempts, 1);
    expect(retried.lastError, 'offline');
    expect(retried.lastAttemptAt?.isUtc, isTrue);

    await dao.complete(first);
    expect((await dao.watchCounts().first).total, 1);
  });

  test('DAO providers use the overridden database', () {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    expect(container.read(productsDaoProvider), same(db.productsDao));
    expect(container.read(syncQueueDaoProvider), same(db.syncQueueDao));
  });
}
