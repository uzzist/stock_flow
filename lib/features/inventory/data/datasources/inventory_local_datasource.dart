import 'dart:convert';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/inventory_transactions_dao.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/database/tables/sync_queue.dart';

class InventoryLocalDatasource {
  final AppDatabase _db;

  InventoryLocalDatasource(this._db);

  Stream<List<MovementWithProduct>> watchMovements({
    int? productId,
    StockMovementType? type,
  }) => _db.inventoryTransactionsDao.watchMovements(
    productId: productId,
    type: type,
  );

  Future<void> record({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  }) => _db.transaction(() async {
    final row = await _db.inventoryTransactionsDao.recordMovement(
      productId: productId,
      type: type,
      quantityDelta: quantityDelta,
      note: note,
    );
    await _db.syncQueueDao.enqueue(
      entityType: SyncEntityType.inventoryTransaction,
      entityId: row.id,
      operation: SyncOperation.create,
      payload: jsonEncode({'productId': productId, 'stock': row.stockAfter}),
    );
  });
}
