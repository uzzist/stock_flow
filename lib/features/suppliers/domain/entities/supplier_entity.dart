import 'package:freezed_annotation/freezed_annotation.dart';

part 'supplier_entity.freezed.dart';

@freezed
abstract class SupplierEntity with _$SupplierEntity {
  const factory SupplierEntity({
    required int id,
    required String name,
    String? contactName,
    String? email,
    String? phone,
  }) = _SupplierEntity;
}
