import 'package:drift/drift.dart';

import '../app_database.dart';
import '../database_exceptions.dart';
import '../stock_movement_type.dart';
import '../tables/inventory_transactions.dart';
import '../tables/products.dart';

part 'inventory_transactions_dao.g.dart';

typedef MovementWithProduct = ({
  InventoryTransactionRow movement,
  String productName,
});

@DriftAccessor(tables: [InventoryTransactions, Products])
class InventoryTransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$InventoryTransactionsDaoMixin {
  InventoryTransactionsDao(super.db);

  Stream<List<MovementWithProduct>> watchMovements({
    int? productId,
    StockMovementType? type,
    int limit = 100,
  }) {
    final query =
        select(inventoryTransactions).join([
            innerJoin(
              products,
              products.id.equalsExp(inventoryTransactions.productId),
            ),
          ])
          ..orderBy([OrderingTerm.desc(inventoryTransactions.id)])
          ..limit(limit);
    if (productId != null) {
      query.where(inventoryTransactions.productId.equals(productId));
    }
    if (type != null) {
      query.where(inventoryTransactions.type.equalsValue(type));
    }
    return query
        .map(
          (row) => (
            movement: row.readTable(inventoryTransactions),
            productName: row.readTable(products).name,
          ),
        )
        .watch();
  }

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
