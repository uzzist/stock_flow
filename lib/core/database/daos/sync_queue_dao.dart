import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_queue.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  /// Number of local changes the server has not accepted yet.
  Stream<int> watchUnsyncedCount() => syncQueue.count().watchSingle();

  /// Queues a write. Call this in the same transaction as the write itself.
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

  /// Oldest pending entries first, so changes replay in the order they happened.
  Future<List<SyncQueueRow>> getPending({int limit = 20}) =>
      (select(syncQueue)
            ..where((e) => e.status.equalsValue(SyncStatus.pending))
            ..orderBy([(e) => OrderingTerm.asc(e.id)])
            ..limit(limit))
          .get();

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

  /// Removes an entry the server has accepted.
  Future<void> complete(int id) =>
      (delete(syncQueue)..where((e) => e.id.equals(id))).go();

  /// Makes failed entries, and entries interrupted by an app restart, pending
  /// again. Only call this while no sync is running.
  Future<int> requeueUnfinished() =>
      (update(syncQueue)
            ..where((e) => e.status.equalsValue(SyncStatus.pending).not()))
          .write(const SyncQueueCompanion(status: Value(SyncStatus.pending)));
}
