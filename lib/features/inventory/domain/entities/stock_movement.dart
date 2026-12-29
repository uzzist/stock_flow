import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/database/stock_movement_type.dart';

part 'stock_movement.freezed.dart';

@freezed
abstract class StockMovement with _$StockMovement {
  const factory StockMovement({
    required int id,
    required int productId,
    required String productName,
    required StockMovementType type,
    required int quantityDelta,
    required int stockAfter,
    required DateTime createdAt,
    String? note,
  }) = _StockMovement;
}
