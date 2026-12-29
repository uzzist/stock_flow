import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables/sync_queue.dart';
import '../../../core/network/api_exception.dart';
import 'sync_gateway.dart';

class SyncService {
  static const _retryableStatuses = {401, 408, 429};

  final AppDatabase _db;
  final SyncGateway _gateway;

  SyncService(this._db, this._gateway);

  Future<void> run() async {
    final queue = _db.syncQueueDao;
    await queue.requeueInterrupted();

    // Changes to a product must arrive in order, so one rejected change holds
    // back the later ones for the same product.
    final blocked = {
      for (final entry in await queue.getFailed()) _productId(entry),
    };

    while (true) {
      final entries = await queue.getPending();
      if (entries.isEmpty) return;

      for (final entry in entries) {
        final productId = _productId(entry);
        if (blocked.contains(productId)) {
          await queue.markFailed(entry.id, 'An earlier change failed.');
          continue;
        }
        await queue.markInProgress(entry.id);
        try {
          await _push(entry, productId);
          await queue.complete(entry.id);
        } on ApiException catch (e) {
          if (_canRetry(e)) {
            await queue.markPending(entry.id, e.message);
            return;
          }
          await queue.markFailed(entry.id, e.message);
          blocked.add(productId);
        } catch (e) {
          await queue.markFailed(entry.id, '$e');
          blocked.add(productId);
        }
      }
    }
  }

  Future<void> _push(SyncQueueRow entry, int productId) async {
    final remoteIds = await _db.productsDao.getRemoteIds([productId]);
    await _gateway.push(
      SyncChange(
        entityType: entry.entityType,
        operation: entry.operation,
        remoteProductId: remoteIds.firstOrNull,
        payload: _payload(entry),
      ),
    );
  }

  bool _canRetry(ApiException error) {
    final status = error.statusCode;
    return status == null ||
        status >= 500 ||
        _retryableStatuses.contains(status);
  }

  int _productId(SyncQueueRow entry) =>
      entry.entityType == SyncEntityType.inventoryTransaction
      ? _payload(entry)['productId'] as int
      : entry.entityId;

  Map<String, dynamic> _payload(SyncQueueRow entry) =>
      jsonDecode(entry.payload) as Map<String, dynamic>;
}
