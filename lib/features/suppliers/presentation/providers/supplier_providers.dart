import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../data/repositories/supplier_repository_impl.dart';
import '../../domain/entities/supplier_entity.dart';
import '../../domain/repositories/supplier_repository.dart';

final supplierRepositoryProvider = Provider<SupplierRepository>(
  (ref) => SupplierRepositoryImpl(ref.watch(suppliersDaoProvider)),
);

final suppliersProvider = StreamProvider.autoDispose<List<SupplierEntity>>(
  (ref) => ref.watch(supplierRepositoryProvider).watchSuppliers(),
);
