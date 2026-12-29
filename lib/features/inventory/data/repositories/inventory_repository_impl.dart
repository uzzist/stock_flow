import '../../../../core/database/database_exceptions.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/inventory_failure.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_local_datasource.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryLocalDatasource _local;

  InventoryRepositoryImpl(this._local);

  @override
  Stream<List<StockMovement>> watchMovements({
    int? productId,
    StockMovementType? type,
  }) => _local
      .watchMovements(productId: productId, type: type)
      .map(
        (rows) => [
          for (final (:movement, :productName) in rows)
            StockMovement(
              id: movement.id,
              productId: movement.productId,
              productName: productName,
              type: movement.type,
              quantityDelta: movement.quantityDelta,
              stockAfter: movement.stockAfter,
              createdAt: movement.createdAt,
              note: movement.note,
            ),
        ],
      );

  @override
  Future<void> record({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  }) async {
    try {
      await _local.record(
        productId: productId,
        type: type,
        quantityDelta: quantityDelta,
        note: note,
      );
    } on InsufficientStockException catch (e) {
      throw NotEnoughStockFailure(e.available);
    } on ProductNotFoundException {
      throw const ProductUnavailableFailure();
    } catch (_) {
      throw const InventoryStorageFailure();
    }
  }
}
