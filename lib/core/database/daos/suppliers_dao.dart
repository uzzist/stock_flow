import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/suppliers.dart';

part 'suppliers_dao.g.dart';

@DriftAccessor(tables: [Suppliers])
class SuppliersDao extends DatabaseAccessor<AppDatabase>
    with _$SuppliersDaoMixin {
  SuppliersDao(super.db);

  Stream<List<SupplierRow>> watchAll() =>
      (select(suppliers)..orderBy([(s) => OrderingTerm.asc(s.name)])).watch();

  Future<SupplierRow?> getById(int id) =>
      (select(suppliers)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<int> insertSupplier(SuppliersCompanion entry) =>
      into(suppliers).insert(entry);

  /// Returns whether a supplier with [id] existed.
  Future<bool> updateSupplier(int id, SuppliersCompanion changes) async {
    final count = await (update(suppliers)..where((s) => s.id.equals(id)))
        .write(changes.copyWith(updatedAt: Value(DateTime.now().toUtc())));
    return count > 0;
  }

  /// Products from this supplier are kept without a supplier.
  Future<bool> deleteSupplier(int id) async {
    final count = await (delete(suppliers)..where((s) => s.id.equals(id))).go();
    return count > 0;
  }
}
