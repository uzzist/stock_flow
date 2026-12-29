import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/database/app_database.dart';
import 'package:stock_flow/core/database/database_providers.dart';
import 'package:stock_flow/core/database/stock_movement_type.dart';
import 'package:stock_flow/core/database/tables/sync_queue.dart';
import 'package:stock_flow/core/network/api_exception.dart';
import 'package:stock_flow/core/network/connectivity.dart';
import 'package:stock_flow/features/auth/domain/user_entity.dart';
import 'package:stock_flow/features/auth/presentation/providers/auth_provider.dart';
import 'package:stock_flow/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:stock_flow/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stock_flow/features/inventory/domain/inventory_failure.dart';
import 'package:stock_flow/features/sync/data/sync_gateway.dart';
import 'package:stock_flow/features/sync/data/sync_service.dart';
import 'package:stock_flow/features/sync/presentation/providers/sync_providers.dart';

class _FakeGateway implements SyncGateway {
  final pushed = <SyncChange>[];
  ApiException? Function(SyncChange change)? failure;

  @override
  Future<void> push(SyncChange change) async {
    if (failure?.call(change) case final error?) throw error;
    pushed.add(change);
  }
}

class _SignedIn extends AuthNotifier {
  @override
  Future<UserEntity?> build() async =>
      const UserEntity(id: '1', email: 'a@b.co', name: 'Test');
}

void main() {
  late AppDatabase db;
  late _FakeGateway gateway;
  late SyncService service;
  late InventoryRepositoryImpl inventory;

  setUp(() {
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    gateway = _FakeGateway();
    service = SyncService(db, gateway);
    inventory = InventoryRepositoryImpl(InventoryLocalDatasource(db));
  });
  tearDown(() => db.close());

  Future<int> addProduct(int remoteId) => db.productsDao.insertProduct(
    ProductsCompanion.insert(
      remoteId: Value(remoteId),
      sku: 'SKU-$remoteId',
      name: 'Product $remoteId',
      priceMinor: 100,
      stockQuantity: const Value(10),
    ),
  );

  Future<void> issue(int productId, int quantity) => inventory.record(
    productId: productId,
    type: StockMovementType.issue,
    quantityDelta: -quantity,
  );

  Future<(int, int)> counts() async {
    final counts = await db.syncQueueDao.watchCounts().first;
    return (counts.waiting, counts.failed);
  }

  test('a movement is stored, queued and pushed with its balance', () async {
    final id = await addProduct(7);
    await issue(id, 4);
    expect(await counts(), (1, 0));

    await service.run();

    expect(gateway.pushed.single.remoteProductId, 7);
    expect(gateway.pushed.single.payload['stock'], 6);
    expect(await counts(), (0, 0));
    final movement = (await inventory.watchMovements().first).single;
    expect(movement.productName, 'Product 7');
    expect(movement.quantityDelta, -4);
  });

  test('a movement beyond the stock is refused and not queued', () async {
    final id = await addProduct(7);
    await expectLater(issue(id, 11), throwsA(isA<NotEnoughStockFailure>()));
    expect(await counts(), (0, 0));
  });

  test('losing the connection keeps every change in order', () async {
    final id = await addProduct(7);
    await issue(id, 1);
    await issue(id, 1);
    gateway.failure = (_) => const ApiException(message: 'offline');

    await service.run();
    expect(await counts(), (2, 0));

    gateway.failure = null;
    await service.run();
    expect([for (final c in gateway.pushed) c.payload['stock']], [9, 8]);
  });

  test('a rejected change holds back only its own product', () async {
    final bad = await addProduct(1);
    final good = await addProduct(2);
    await issue(bad, 1);
    await issue(good, 1);
    await issue(bad, 1);
    gateway.failure = (change) => change.remoteProductId == 1
        ? const ApiException(message: 'invalid', statusCode: 400)
        : null;

    await service.run();
    expect(await counts(), (0, 2));
    expect(gateway.pushed.single.remoteProductId, 2);

    gateway.failure = null;
    await issue(bad, 1);
    await service.run();
    expect(await counts(), (0, 3));

    await db.syncQueueDao.retryFailed();
    await service.run();
    expect(
      [for (final c in gateway.pushed.skip(1)) c.payload['stock']],
      [9, 8, 7],
    );
  });

  test('a change interrupted by a restart is sent again', () async {
    final id = await addProduct(7);
    await issue(id, 1);
    final [entry] = await db.syncQueueDao.getPending();
    await db.syncQueueDao.markInProgress(entry.id);

    await service.run();
    expect(gateway.pushed, hasLength(1));
    expect(await counts(), (0, 0));
  });

  test('changes sync on reconnect and right after they are made', () async {
    final online = StreamController<bool>();
    addTearDown(online.close);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        syncServiceProvider.overrideWithValue(service),
        authNotifierProvider.overrideWith(_SignedIn.new),
        isOnlineProvider.overrideWith((ref) => online.stream),
      ],
    );
    addTearDown(container.dispose);
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    final id = await addProduct(7);
    container.listen(syncControllerProvider, (_, _) {});
    await container.read(authNotifierProvider.future);
    gateway.failure = (_) => const ApiException(message: 'offline');
    online.add(false);
    await settle();
    await issue(id, 1);
    await settle();
    expect(gateway.pushed, isEmpty);

    gateway.failure = null;
    online.add(true);
    await settle();
    expect(gateway.pushed, hasLength(1));

    await issue(id, 1);
    await settle();
    expect(gateway.pushed, hasLength(2));
    expect(container.read(syncControllerProvider), isFalse);
  });

  test('a change that cannot be read is reported as failed', () async {
    await db.syncQueueDao.enqueue(
      entityType: SyncEntityType.product,
      entityId: 1,
      operation: SyncOperation.update,
      payload: 'not json',
    );
    await service.run();
    expect(await counts(), (0, 1));
  });
}
