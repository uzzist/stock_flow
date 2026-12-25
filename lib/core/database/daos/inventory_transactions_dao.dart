import 'package:drift/drift.dart';

import '../app_database.dart';
import '../database_exceptions.dart';
import '../tables/inventory_transactions.dart';
import '../tables/products.dart';

part 'inventory_transactions_dao.g.dart';

@DriftAccessor(tables: [InventoryTransactions, Products])
class InventoryTransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$InventoryTransactionsDaoMixin {
  InventoryTransactionsDao(super.db);

  /// Newest movements first.
  Stream<List<InventoryTransactionRow>> watchRecent({int limit = 50}) =>
      (select(inventoryTransactions)
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(limit))
          .watch();

  /// Newest movements of one product first.
  Stream<List<InventoryTransactionRow>> watchForProduct(int productId) =>
      (select(inventoryTransactions)
            ..where((t) => t.productId.equals(productId))
            ..orderBy([(t) => OrderingTerm.desc(t.id)]))
          .watch();

  /// Appends a movement to the ledger and updates the product's on-hand
  /// quantity in one transaction. This is the only way stock changes.
  ///
  /// [quantityDelta] is signed: positive for a receipt, negative for an issue.
  /// Throws [ProductNotFoundException] or [InsufficientStockException].
  Future<InventoryTransactionRow> recordMovement({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  }) {
    final isValid = switch (type) {
      StockMovementType.receive => quantityDelta > 0,
      StockMovementType.issue => quantityDelta < 0,
      StockMovementType.adjustment => quantityDelta != 0,
    };
    if (!isValid) {
      throw ArgumentError.value(
        quantityDelta,
        'quantityDelta',
        'not valid for a ${type.name} movement',
      );
    }

    return transaction(() async {
      final product =
          await (select(products)
                ..where((p) => p.id.equals(productId) & p.deletedAt.isNull()))
              .getSingleOrNull();
      if (product == null) throw ProductNotFoundException(productId);

      final stockAfter = product.stockQuantity + quantityDelta;
      if (stockAfter < 0) {
        throw InsufficientStockException(
          available: product.stockQuantity,
          requested: -quantityDelta,
        );
      }

      await (update(products)..where((p) => p.id.equals(productId))).write(
        ProductsCompanion(
          stockQuantity: Value(stockAfter),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
      return into(inventoryTransactions).insertReturning(
        InventoryTransactionsCompanion.insert(
          productId: productId,
          type: type,
          quantityDelta: quantityDelta,
          stockAfter: stockAfter,
          note: Value(note),
        ),
      );
    });
  }
}
