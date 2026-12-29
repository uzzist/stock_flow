import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/database/app_database.dart';
import 'package:stock_flow/core/database/tables/sync_queue.dart';
import 'package:stock_flow/core/network/api_exception.dart';
import 'package:stock_flow/features/products/data/datasources/product_local_datasource.dart';
import 'package:stock_flow/features/products/data/datasources/product_remote_datasource.dart';
import 'package:stock_flow/features/products/data/models/category_model.dart';
import 'package:stock_flow/features/products/data/models/product_model.dart';
import 'package:stock_flow/features/products/data/repositories/product_repository_impl.dart';
import 'package:stock_flow/features/products/domain/entities/product_draft.dart';
import 'package:stock_flow/features/products/domain/entities/product_filter.dart';
import 'package:stock_flow/features/products/domain/product_failure.dart';

class _FakeRemote implements ProductRemoteDatasource {
  Object? error;
  String title = 'Mascara';
  var updatedAt = '2026-01-01T00:00:00.000Z';

  @override
  Future<List<ProductModel>> fetchProducts() async {
    if (error case final error?) throw error;
    return [
      ProductModel.fromJson({
        'id': 1,
        'title': title,
        'sku': 'BEA-1',
        'category': 'beauty',
        'price': 9.99,
        'stock': 5,
        'meta': {'barcode': '123', 'updatedAt': updatedAt},
      }),
    ];
  }

  @override
  Future<List<CategoryModel>> fetchCategories() async => [
    const CategoryModel(slug: 'beauty', name: 'Beauty'),
  ];
}

void main() {
  late AppDatabase db;
  late _FakeRemote remote;
  late ProductRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    remote = _FakeRemote();
    repository = ProductRepositoryImpl(remote, ProductLocalDatasource(db));
  });
  tearDown(() => db.close());

  ProductDraft draft({String sku = 'NEW-1', String name = 'Box'}) =>
      ProductDraft(
        sku: sku,
        name: name,
        description: '',
        priceMinor: 250,
        reorderLevel: 2,
        openingStock: 7,
      );

  test('refresh caches products with their category', () async {
    await repository.refresh();

    final product =
        (await repository.watchProducts(const ProductFilter()).first).single;
    final category = (await repository.watchCategories().first).single;
    expect(product.name, 'Mascara');
    expect(product.priceMinor, 999);
    expect(product.barcode, '123');
    expect(product.categoryId, category.id);
  });

  test('a failed refresh reports the cause and keeps the cache', () async {
    await repository.refresh();
    remote.error = const ApiException(message: 'Offline');

    await expectLater(
      repository.refresh(),
      throwsA(
        isA<ProductSyncFailure>().having(
          (f) => f.message,
          'message',
          'Offline',
        ),
      ),
    );
    expect(
      await repository.watchProducts(const ProductFilter()).first,
      hasLength(1),
    );
  });

  test('refresh only replaces synced edits with newer server data', () async {
    await repository.refresh();
    final id =
        (await repository.watchProducts(const ProductFilter()).first).single.id;
    await repository.update(id, draft(sku: 'BEA-1', name: 'My name'));

    remote.title = 'Server name';
    await repository.refresh();
    expect((await repository.watchProduct(id).first)?.name, 'My name');

    final [entry] = await db.syncQueueDao.getPending();
    await db.syncQueueDao.complete(entry.id);
    await repository.refresh();
    expect((await repository.watchProduct(id).first)?.name, 'My name');

    remote.updatedAt = '2026-01-02T00:00:00.000Z';
    await repository.refresh();
    expect((await repository.watchProduct(id).first)?.name, 'Server name');
  });

  test('create, update and delete are queued for sync', () async {
    final id = await repository.create(draft());
    expect((await repository.watchProduct(id).first)?.stockQuantity, 7);
    await repository.update(id, draft(name: 'Crate'));
    await repository.delete(id);
    expect(await repository.watchProduct(id).first, isNull);

    final queue = await db.syncQueueDao.getPending();
    expect([for (final e in queue) e.operation], SyncOperation.values);
    expect(jsonDecode(queue.first.payload), containsPair('price', 2.5));
  });

  test('a rejected write is not queued', () async {
    await repository.create(draft());

    await expectLater(
      repository.create(draft()),
      throwsA(isA<DuplicateSkuFailure>()),
    );
    await expectLater(
      repository.update(404, draft(sku: 'OTHER')),
      throwsA(isA<ProductMissingFailure>()),
    );
    expect(await db.syncQueueDao.getPending(), hasLength(1));
  });
}
