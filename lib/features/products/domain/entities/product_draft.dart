import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_draft.freezed.dart';

@freezed
abstract class ProductDraft with _$ProductDraft {
  const factory ProductDraft({
    required String sku,
    required String name,
    required String description,
    required int priceMinor,
    required int reorderLevel,
    int? categoryId,
    String? barcode,

    @Default(0) int openingStock,
  }) = _ProductDraft;
}
