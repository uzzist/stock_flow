import '../../../../core/database/daos/suppliers_dao.dart';
import '../../domain/entities/supplier_entity.dart';
import '../../domain/repositories/supplier_repository.dart';

class SupplierRepositoryImpl implements SupplierRepository {
  final SuppliersDao _dao;

  SupplierRepositoryImpl(this._dao);

  @override
  Stream<List<SupplierEntity>> watchSuppliers() => _dao.watchAll().map(
    (rows) => [
      for (final row in rows)
        SupplierEntity(
          id: row.id,
          name: row.name,
          contactName: row.contactName,
          email: row.email,
          phone: row.phone,
        ),
    ],
  );
}
