import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_queue.dart';

part 'sync_queue_dao.g.dart';

class SyncCounts {
  final int waiting;
  final int failed;

  const SyncCounts(this.waiting, this.failed);

  int get total => waiting + failed;
}

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  Stream<SyncCounts> watchCounts() {
    final failed = syncQueue.id.count(
      filter: syncQueue.status.equalsValue(SyncStatus.failed),
    );
    final total = syncQueue.id.count();
    return (selectOnly(syncQueue)..addColumns([failed, total])).map((row) {
      final failedCount = row.read(failed)!;
      return SyncCounts(row.read(total)! - failedCount, failedCount);
    }).watchSingle();
  }

  Future<int> enqueue({
    required SyncEntityType entityType,
    required int entityId,
    required SyncOperation operation,
    required String payload,
  }) => into(syncQueue).insert(
    SyncQueueCompanion.insert(
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
    ),
  );

  Future<List<SyncQueueRow>> getPending({int limit = 20}) =>
      (select(syncQueue)
            ..where((e) => e.status.equalsValue(SyncStatus.pending))
            ..orderBy([(e) => OrderingTerm.asc(e.id)])
            ..limit(limit))
          .get();

  Future<Set<int>> getUnsyncedIds(SyncEntityType type) async {
    final rows = await (select(
      syncQueue,
    )..where((e) => e.entityType.equalsValue(type))).get();
    return {for (final row in rows) row.entityId};
  }

  Future<void> markInProgress(int id) =>
      (update(syncQueue)..where((e) => e.id.equals(id))).write(
        SyncQueueCompanion.custom(
          status: Constant(SyncStatus.inProgress.name),
          attempts: syncQueue.attempts + const Constant(1),
          lastAttemptAt: Variable(DateTime.now().toUtc()),
        ),
      );

  Future<void> markFailed(int id, String error) =>
      (update(syncQueue)..where((e) => e.id.equals(id))).write(
        SyncQueueCompanion(
          status: const Value(SyncStatus.failed),
          lastError: Value(error),
        ),
      );

  Future<void> complete(int id) =>
      (delete(syncQueue)..where((e) => e.id.equals(id))).go();

  Future<List<SyncQueueRow>> getFailed() => (select(
    syncQueue,
  )..where((e) => e.status.equalsValue(SyncStatus.failed))).get();

  Future<void> markPending(int id, String error) =>
      (update(syncQueue)..where((e) => e.id.equals(id))).write(
        SyncQueueCompanion(
          status: const Value(SyncStatus.pending),
          lastError: Value(error),
        ),
      );

  Future<void> requeueInterrupted() => _requeue(SyncStatus.inProgress);

  Future<void> retryFailed() => _requeue(SyncStatus.failed);

  Future<void> _requeue(SyncStatus status) =>
      (update(syncQueue)..where((e) => e.status.equalsValue(status))).write(
        const SyncQueueCompanion(status: Value(SyncStatus.pending)),
      );
}
