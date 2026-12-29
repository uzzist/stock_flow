import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/daos/sync_queue_dao.dart';
import '../../../../core/network/connectivity.dart';
import '../../../../core/utils/context_extensions.dart';
import '../providers/sync_providers.dart';

class SyncCard extends ConsumerWidget {
  const SyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts =
        ref.watch(syncCountsProvider).value ?? const SyncCounts(0, 0);
    final isSyncing = ref.watch(syncControllerProvider);
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final controller = ref.read(syncControllerProvider.notifier);

    final (icon, color, title) = switch (counts) {
      _ when isSyncing => (Icons.sync, context.semanticColors.info, 'Syncing…'),
      SyncCounts(failed: > 0) => (
        Icons.sync_problem,
        context.semanticColors.error,
        '${_changes(counts.failed)} could not be synced',
      ),
      SyncCounts(waiting: > 0) => (
        Icons.cloud_upload_outlined,
        context.semanticColors.warning,
        '${_changes(counts.waiting)} waiting to sync',
      ),
      _ => (
        Icons.cloud_done_outlined,
        context.semanticColors.success,
        'Everything is synced',
      ),
    };

    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: isOnline
            ? null
            : const Text('Offline. Changes sync when you reconnect.'),
        trailing: isSyncing || !isOnline || counts.total == 0
            ? null
            : TextButton(
                onPressed: counts.failed > 0
                    ? controller.retryFailed
                    : controller.sync,
                child: Text(counts.failed > 0 ? 'Retry' : 'Sync now'),
              ),
      ),
    );
  }

  static String _changes(int count) =>
      count == 1 ? '1 change' : '$count changes';
}
