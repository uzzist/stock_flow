import 'package:stock_flow/core/database/daos/sync_queue_dao.dart';
import 'package:stock_flow/core/network/connectivity.dart';
import 'package:stock_flow/features/sync/presentation/providers/sync_providers.dart';

final fakeSyncOverrides = [
  isOnlineProvider.overrideWith((ref) => Stream.value(false)),
  syncCountsProvider.overrideWith(
    (ref) => Stream.value(const SyncCounts(0, 0)),
  ),
];
