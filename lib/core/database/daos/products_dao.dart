import 'package:drift/drift.dart';

import '../app_database.dart';
import '../product_query.dart';
import '../tables/products.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.db);

  Stream<List<ProductRow>> watchProducts({
    String search = '',
    int? categoryId,
    StockLevel? stockLevel,
    ProductSort sort = ProductSort.name,
  }) {
    final query = select(products)..where((p) => p.deletedAt.isNull());

    final term = search.trim();
    if (term.isNotEmpty) {
      // Escape LIKE wildcards so % and _ match literally.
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

  Stream<ProductRow?> watchById(int id) => _activeById(id).watchSingleOrNull();

  Future<ProductRow?> getById(int id) => _activeById(id).getSingleOrNull();

  Future<ProductRow?> getActiveBySku(String sku) => (select(
    products,
  )..where((p) => p.sku.equals(sku) & p.deletedAt.isNull())).getSingleOrNull();

  Future<List<ProductRow>> getByCode(String code) {
    // A 12-digit UPC-A code is the same as an EAN-13 code with a leading zero.
    final codes = [
      code,
      if (RegExp(r'^\d{12}$').hasMatch(code)) '0$code',
      if (RegExp(r'^0\d{12}$').hasMatch(code)) code.substring(1),
    ];
    return (select(products)..where(
          (p) =>
              p.deletedAt.isNull() &
              (p.barcode.isIn(codes) | p.sku.equals(code)),
        ))
        .get();
  }

  Future<Set<int>> getRemoteIds(Iterable<int> ids) async {
    final rows = await (select(
      products,
    )..where((p) => p.id.isIn(ids) & p.remoteId.isNotNull())).get();
    return {for (final row in rows) row.remoteId!};
  }

  Future<int> insertProduct(ProductsCompanion entry) =>
      into(products).insert(entry);

  Future<bool> updateDetails(int id, ProductsCompanion changes) async {
    final count =
        await (update(
          products,
        )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).write(
          changes.copyWith(
            // Stock only changes through the ledger.
            stockQuantity: const Value.absent(),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
    return count > 0;
  }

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

  Future<Map<int, DateTime>> getRemoteVersions() async {
    final rows =
        await (select(products)..where(
              (p) => p.remoteId.isNotNull() & p.remoteUpdatedAt.isNotNull(),
            ))
            .get();
    return {for (final row in rows) row.remoteId!: row.remoteUpdatedAt!};
  }

  // Existing stock and deletions stay local; the server only sets opening stock.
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
