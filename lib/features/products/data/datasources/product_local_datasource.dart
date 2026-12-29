import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/sync_queue.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/product_failure.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

class ProductLocalDatasource {
  final AppDatabase _db;

  ProductLocalDatasource(this._db);

  Stream<List<ProductRow>> watchProducts(ProductFilter filter) =>
      _db.productsDao.watchProducts(
        search: filter.search,
        categoryId: filter.categoryId,
        stockLevel: filter.stockLevel,
        sort: filter.sort,
      );

  Stream<ProductRow?> watchProduct(int id) => _db.productsDao.watchById(id);

  Future<List<ProductRow>> findByCode(String code) =>
      _db.productsDao.getByCode(code);

  Stream<List<CategoryRow>> watchCategories() => _db.categoriesDao.watchAll();

  Future<void> cacheRemote(
    List<ProductModel> products,
    List<CategoryModel> categories,
  ) => _db.transaction(() async {
    final categoryIds = <String, int>{};
    for (final category in categories) {
      categoryIds[category.slug] = await _db.categoriesDao.upsertBySlug(
        slug: category.slug,
        name: category.name,
      );
    }

    // Skip products with unsynced edits so the server cannot overwrite them.
    final unsynced = await _db.productsDao.getRemoteIds(
      await _db.syncQueueDao.getUnsyncedIds(SyncEntityType.product),
    );
    final versions = await _db.productsDao.getRemoteVersions();
    bool isNewer(ProductModel product) {
      final known = versions[product.id];
      final updatedAt = product.meta?.updatedAt;
      return known == null || updatedAt == null || updatedAt.isAfter(known);
    }

    await _db.productsDao.upsertRemote([
      for (final product in products)
        if (!unsynced.contains(product.id) && isNewer(product))
          ProductsCompanion.insert(
            remoteId: Value(product.id),
            remoteUpdatedAt: Value(product.meta?.updatedAt?.toUtc()),
            sku: product.sku,
            name: product.title,
            description: Value(product.description),
            categoryId: Value(categoryIds[product.category]),
            priceMinor: (product.price * 100).round(),
            stockQuantity: Value(product.stock),
            barcode: Value(product.meta?.barcode),
            thumbnailUrl: Value(product.thumbnail),
          ),
    ]);
  });

  Future<int> create(ProductDraft draft) => _db.transaction(() async {
    await _ensureSkuIsFree(draft.sku);
    final id = await _db.productsDao.insertProduct(
      ProductsCompanion.insert(
        sku: draft.sku,
        name: draft.name,
        description: Value(draft.description),
        categoryId: Value(draft.categoryId),
        priceMinor: draft.priceMinor,
        stockQuantity: Value(draft.openingStock),
        reorderLevel: Value(draft.reorderLevel),
        barcode: Value(draft.barcode),
      ),
    );
    await _enqueue(id, SyncOperation.create, {
      ...await _payload(draft),
      'stock': draft.openingStock,
    });
    return id;
  });

  Future<void> update(int id, ProductDraft draft) => _db.transaction(() async {
    await _ensureSkuIsFree(draft.sku, exceptId: id);
    final updated = await _db.productsDao.updateDetails(
      id,
      ProductsCompanion(
        sku: Value(draft.sku),
        name: Value(draft.name),
        description: Value(draft.description),
        categoryId: Value(draft.categoryId),
        priceMinor: Value(draft.priceMinor),
        reorderLevel: Value(draft.reorderLevel),
        barcode: Value(draft.barcode),
      ),
    );
    if (!updated) throw const ProductMissingFailure();
    await _enqueue(id, SyncOperation.update, await _payload(draft));
  });

  Future<void> delete(int id) => _db.transaction(() async {
    final deleted = await _db.productsDao.softDelete(id);
    if (!deleted) throw const ProductMissingFailure();
    await _enqueue(id, SyncOperation.delete, const {});
  });

  Future<void> _ensureSkuIsFree(String sku, {int? exceptId}) async {
    final existing = await _db.productsDao.getActiveBySku(sku);
    if (existing != null && existing.id != exceptId) {
      throw DuplicateSkuFailure(sku);
    }
  }

  Future<void> _enqueue(
    int id,
    SyncOperation operation,
    Map<String, Object?> payload,
  ) => _db.syncQueueDao.enqueue(
    entityType: SyncEntityType.product,
    entityId: id,
    operation: operation,
    payload: jsonEncode(payload),
  );

  Future<Map<String, Object?>> _payload(ProductDraft draft) async => {
    'title': draft.name,
    'sku': draft.sku,
    'description': draft.description,
    'price': draft.priceMinor / 100,
    if (draft.categoryId case final id?)
      'category': (await _db.categoriesDao.getById(id))?.slug,
    'reorderLevel': draft.reorderLevel,
    'barcode': draft.barcode,
  };
}
