import 'dart:async';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/product_failure.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource _remote;
  final ProductLocalDatasource _local;

  ProductRepositoryImpl(this._remote, this._local);

  @override
  Stream<List<ProductEntity>> watchProducts(ProductFilter filter) => _local
      .watchProducts(filter)
      .map((rows) => [for (final row in rows) _toEntity(row)]);

  @override
  Stream<ProductEntity?> watchProduct(int id) =>
      _local.watchProduct(id).map((row) => row == null ? null : _toEntity(row));

  @override
  Future<List<ProductEntity>> findByCode(String code) async => [
    for (final row in await _local.findByCode(code)) _toEntity(row),
  ];

  @override
  Stream<List<CategoryEntity>> watchCategories() =>
      _local.watchCategories().map(
        (rows) => [
          for (final row in rows) CategoryEntity(id: row.id, name: row.name),
        ],
      );

  @override
  Future<void> refresh() async {
    try {
      final (products, categories) = await (
        _remote.fetchProducts(),
        _remote.fetchCategories(),
      ).wait;
      await _local.cacheRemote(products, categories);
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?)> catch (e) {
      final cause = (e.errors.$1 ?? e.errors.$2)?.error;
      throw cause is ApiException
          ? ProductSyncFailure(cause.message)
          : const ProductSyncFailure();
    } catch (_) {
      throw const ProductSyncFailure();
    }
  }

  @override
  Future<int> create(ProductDraft draft) => _guard(() => _local.create(draft));

  @override
  Future<void> update(int id, ProductDraft draft) =>
      _guard(() => _local.update(id, draft));

  @override
  Future<void> delete(int id) => _guard(() => _local.delete(id));

  Future<T> _guard<T>(Future<T> Function() write) async {
    try {
      return await write();
    } on ProductFailure {
      rethrow;
    } catch (_) {
      throw const ProductStorageFailure();
    }
  }

  ProductEntity _toEntity(ProductRow row) => ProductEntity(
    id: row.id,
    sku: row.sku,
    name: row.name,
    description: row.description,
    priceMinor: row.priceMinor,
    stockQuantity: row.stockQuantity,
    reorderLevel: row.reorderLevel,
    categoryId: row.categoryId,
    barcode: row.barcode,
    thumbnailUrl: row.thumbnailUrl,
  );
}
