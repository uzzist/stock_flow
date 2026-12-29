import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../data/datasources/inventory_local_datasource.dart';
import '../../data/repositories/inventory_repository_impl.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/repositories/inventory_repository.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepositoryImpl(
    InventoryLocalDatasource(ref.watch(appDatabaseProvider)),
  ),
);

class MovementTypeFilter extends Notifier<StockMovementType?> {
  @override
  StockMovementType? build() => null;

  void select(StockMovementType? type) => state = type;
}

final movementTypeFilterProvider =
    NotifierProvider<MovementTypeFilter, StockMovementType?>(
      MovementTypeFilter.new,
    );

final movementsProvider = StreamProvider.autoDispose<List<StockMovement>>(
  (ref) => ref
      .watch(inventoryRepositoryProvider)
      .watchMovements(type: ref.watch(movementTypeFilterProvider)),
);

final productMovementsProvider = StreamProvider.autoDispose
    .family<List<StockMovement>, int>(
      (ref, productId) => ref
          .watch(inventoryRepositoryProvider)
          .watchMovements(productId: productId),
    );

class MovementRecorder extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> record({
    required int productId,
    required StockMovementType type,
    required int quantityDelta,
    String? note,
  }) async {
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();
      state = await AsyncValue.guard(
        () => ref
            .read(inventoryRepositoryProvider)
            .record(
              productId: productId,
              type: type,
              quantityDelta: quantityDelta,
              note: note,
            ),
      );
      return !state.hasError;
    } finally {
      link.close();
    }
  }
}

final movementRecorderProvider =
    AsyncNotifierProvider.autoDispose<MovementRecorder, void>(
      MovementRecorder.new,
    );
