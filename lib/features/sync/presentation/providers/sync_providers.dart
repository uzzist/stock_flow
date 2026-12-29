import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/daos/sync_queue_dao.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/network/connectivity.dart';
import '../../../../core/network/network_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/sync_gateway.dart';
import '../../data/sync_service.dart';

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(appDatabaseProvider),
    DummyJsonSyncGateway(ref.watch(dioClientProvider)),
  ),
);

final syncCountsProvider = StreamProvider<SyncCounts>(
  (ref) => ref.watch(syncQueueDaoProvider).watchCounts(),
);

class SyncController extends Notifier<bool> {
  Future<void>? _running;
  var _runAgain = false;

  @override
  bool build() {
    final isSignedIn = ref.watch(
      authNotifierProvider.select((auth) => auth.value != null),
    );
    if (!isSignedIn) return false;

    ref.listen(isOnlineProvider, fireImmediately: true, (_, online) {
      if (online.value ?? false) unawaited(sync());
    });
    ref.listen(syncCountsProvider.select((counts) => counts.value?.total), (
      previous,
      total,
    ) {
      if (previous != null && total != null && total > previous) {
        unawaited(sync());
      }
    });
    return false;
  }

  Future<void> sync() {
    if (_running != null) {
      _runAgain = true;
      return _running!;
    }
    return _running = _run().whenComplete(() => _running = null);
  }

  Future<void> retryFailed() async {
    await ref.read(syncQueueDaoProvider).retryFailed();
    if (ref.mounted) await sync();
  }

  Future<void> _run() async {
    // Lets build() finish first when the listener fires immediately.
    await Future<void>.value();
    if (!ref.mounted) return;
    state = true;
    try {
      do {
        _runAgain = false;
        await ref.read(syncServiceProvider).run();
      } while (ref.mounted && _runAgain);
    } catch (_) {
      // Unsent changes stay queued for the next attempt.
    } finally {
      if (ref.mounted) state = false;
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, bool>(
  SyncController.new,
);
