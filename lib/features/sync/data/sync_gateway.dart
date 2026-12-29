import '../../../core/database/tables/sync_queue.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class SyncChange {
  final SyncEntityType entityType;
  final SyncOperation operation;
  final int? remoteProductId;
  final Map<String, dynamic> payload;

  const SyncChange({
    required this.entityType,
    required this.operation,
    required this.remoteProductId,
    required this.payload,
  });
}

abstract class SyncGateway {
  Future<void> push(SyncChange change);
}

// DummyJSON accepts writes without storing them, so a product created here
// never gets a server id. Later edits resend it; there is nothing to delete.
class DummyJsonSyncGateway implements SyncGateway {
  final DioClient _dioClient;

  DummyJsonSyncGateway(this._dioClient);

  @override
  Future<void> push(SyncChange change) async {
    final remoteId = change.remoteProductId;
    final path = '${ApiEndpoints.products}/$remoteId';

    switch ((change.entityType, change.operation)) {
      case (SyncEntityType.product, SyncOperation.delete):
        if (remoteId != null) await _dioClient.delete(path);
      case (SyncEntityType.product, _):
        remoteId == null
            ? await _dioClient.post(
                ApiEndpoints.addProduct,
                data: change.payload,
              )
            : await _dioClient.put(path, data: change.payload);
      case (SyncEntityType.inventoryTransaction, _):
        if (remoteId != null) {
          await _dioClient.put(path, data: {'stock': change.payload['stock']});
        }
      case (SyncEntityType.category || SyncEntityType.supplier, _):
        throw UnsupportedError('${change.entityType.name} sync');
    }
  }
}
