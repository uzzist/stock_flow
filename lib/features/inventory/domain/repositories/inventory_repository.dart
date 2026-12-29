import '../../../../core/database/stock_movement_type.dart';
import '../entities/stock_movement.dart';

abstract class InventoryRepository {
  Stream<List<StockMovement>> watchMovements({
    int? productId,
    StockMovementType? type,
  });

  Future<void> record({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  });
}
