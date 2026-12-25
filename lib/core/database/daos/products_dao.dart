import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/products.dart';

part 'products_dao.g.dart';

enum StockLevel { inStock, low, out }

enum ProductSort { name, priceAscending, priceDescending, stock, newest }

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.db);

  /// Active products matching every given filter. [search] matches part of the
  /// name, SKU or barcode, ignoring ASCII case.
  Stream<List<ProductRow>> watchProducts({
    String search = '',
    int? categoryId,
    StockLevel? stockLevel,
    ProductSort sort = ProductSort.name,
  }) {
    final query = select(products)..where((p) => p.deletedAt.isNull());

    final term = search.trim();
    if (term.isNotEmpty) {
      final escaped = term.replaceAllMapped(
        RegExp(r'[\\%_]'),
        (match) => '\\${match[0]}',
      );
      final pattern = '%$escaped%';
      query.where(
        (p) =>
            p.name.like(pattern, escapeChar: r'\') |
            p.sku.like(pattern, escapeChar: r'\') |
            p.barcode.like(pattern, escapeChar: r'\'),
      );
    }
    if (categoryId != null) {
      query.where((p) => p.categoryId.equals(categoryId));
    }
    if (stockLevel != null) {
      query.where(
        (p) => switch (stockLevel) {
          StockLevel.out => p.stockQuantity.equals(0),
          StockLevel.low =>
            p.stockQuantity.isBiggerThanValue(0) &
                p.stockQuantity.isSmallerOrEqual(p.reorderLevel),
          StockLevel.inStock =>
            p.stockQuantity.isBiggerThanValue(0) &
                p.stockQuantity.isBiggerThan(p.reorderLevel),
        },
      );
    }

    query.orderBy([
      (p) => switch (sort) {
        ProductSort.name => OrderingTerm.asc(p.name.collate(Collate.noCase)),
        ProductSort.priceAscending => OrderingTerm.asc(p.priceMinor),
        ProductSort.priceDescending => OrderingTerm.desc(p.priceMinor),
        ProductSort.stock => OrderingTerm.asc(p.stockQuantity),
        ProductSort.newest => OrderingTerm.desc(p.createdAt),
      },
      (p) => OrderingTerm.asc(p.id),
    ]);
    return query.watch();
  }

  /// Emits null when the product does not exist or has been deleted.
  Stream<ProductRow?> watchById(int id) => _activeById(id).watchSingleOrNull();

  Future<ProductRow?> getById(int id) => _activeById(id).getSingleOrNull();

  Future<int> insertProduct(ProductsCompanion entry) =>
      into(products).insert(entry);

  /// Updates product details and returns whether an active product was found.
  /// Any stock quantity in [changes] is ignored: stock moves through
  /// `InventoryTransactionsDao.recordMovement`.
  Future<bool> updateDetails(int id, ProductsCompanion changes) async {
    final count =
        await (update(
          products,
        )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).write(
          changes.copyWith(
            stockQuantity: const Value.absent(),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
    return count > 0;
  }

  /// Hides the product while keeping its stock history.
  Future<bool> softDelete(int id) async {
    final now = DateTime.now().toUtc();
    final count =
        await (update(
          products,
        )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).write(
          ProductsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
    return count > 0;
  }

  /// Caches products from the API, matching existing rows by `remoteId`.
  ///
  /// The remote stock is only an opening balance: once a product is cached, the
  /// local ledger owns its quantity. Local deletions are kept as well.
  Future<void> upsertRemote(List<ProductsCompanion> entries) {
    assert(entries.every((e) => e.remoteId.value != null));
    return batch((b) {
      for (final entry in entries) {
        b.insert(
          products,
          entry,
          onConflict: DoUpdate(
            (_) => entry.copyWith(
              stockQuantity: const Value.absent(),
              createdAt: const Value.absent(),
              deletedAt: const Value.absent(),
              updatedAt: Value(DateTime.now().toUtc()),
            ),
            target: [products.remoteId],
          ),
        );
      }
    });
  }

  SimpleSelectStatement<$ProductsTable, ProductRow> _activeById(int id) =>
      select(products)..where((p) => p.id.equals(id) & p.deletedAt.isNull());
}
