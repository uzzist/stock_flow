import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/database/product_query.dart';

part 'product_entity.freezed.dart';

@freezed
abstract class ProductEntity with _$ProductEntity {
  const factory ProductEntity({
    required int id,
    required String sku,
    required String name,
    required String description,
    required int priceMinor,
    required int stockQuantity,
    required int reorderLevel,
    int? categoryId,
    String? barcode,
    String? thumbnailUrl,
  }) = _ProductEntity;

  const ProductEntity._();

  StockLevel get stockLevel {
    if (stockQuantity <= 0) return StockLevel.out;
    if (stockQuantity <= reorderLevel) return StockLevel.low;
    return StockLevel.inStock;
  }
}
