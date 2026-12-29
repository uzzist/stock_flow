import '../entities/supplier_entity.dart';

abstract class SupplierRepository {
  Stream<List<SupplierEntity>> watchSuppliers();
}
