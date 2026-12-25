import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/database/product_query.dart';

part 'product_filter.freezed.dart';

@freezed
abstract class ProductFilter with _$ProductFilter {
  const factory ProductFilter({
    @Default('') String search,
    int? categoryId,
    StockLevel? stockLevel,
    @Default(ProductSort.name) ProductSort sort,
  }) = _ProductFilter;

  const ProductFilter._();

  bool get isActive =>
      search.trim().isNotEmpty || categoryId != null || stockLevel != null;
}
