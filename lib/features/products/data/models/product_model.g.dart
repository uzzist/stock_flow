// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProductModel _$ProductModelFromJson(Map<String, dynamic> json) =>
    _ProductModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      sku: json['sku'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      stock: (json['stock'] as num).toInt(),
      description: json['description'] as String? ?? '',
      thumbnail: json['thumbnail'] as String?,
      meta: json['meta'] == null
          ? null
          : ProductMetaModel.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProductModelToJson(_ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'sku': instance.sku,
      'category': instance.category,
      'price': instance.price,
      'stock': instance.stock,
      'description': instance.description,
      'thumbnail': instance.thumbnail,
      'meta': instance.meta,
    };

_ProductMetaModel _$ProductMetaModelFromJson(Map<String, dynamic> json) =>
    _ProductMetaModel(
      barcode: json['barcode'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$ProductMetaModelToJson(_ProductMetaModel instance) =>
    <String, dynamic>{
      'barcode': instance.barcode,
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
