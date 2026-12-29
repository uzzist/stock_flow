import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
abstract class ProductModel with _$ProductModel {
  const factory ProductModel({
    required int id,
    required String title,
    required String sku,
    required String category,
    required double price,
    required int stock,
    @Default('') String description,
    String? thumbnail,
    ProductMetaModel? meta,
  }) = _ProductModel;

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);
}

@freezed
abstract class ProductMetaModel with _$ProductMetaModel {
  const factory ProductMetaModel({String? barcode, DateTime? updatedAt}) =
      _ProductMetaModel;

  factory ProductMetaModel.fromJson(Map<String, dynamic> json) =>
      _$ProductMetaModelFromJson(json);
}
