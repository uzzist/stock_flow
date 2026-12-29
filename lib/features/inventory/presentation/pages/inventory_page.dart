import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/stock_movement_type.dart';
import '../../../../core/widgets/message_view.dart';
import '../providers/inventory_providers.dart';
import '../widgets/movement_tile.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  static const double _maxContentWidth = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(movementTypeFilterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'record_movement',
        onPressed: () => context.pushNamed(AppRoutes.recordMovementName),
        icon: const Icon(Icons.swap_vert),
        label: const Text('Record movement'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.paddingHorizontalMd,
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final type in StockMovementType.values)
                      FilterChip(
                        label: Text(type.label),
                        selected: selected == type,
                        onSelected: (isSelected) => ref
                            .read(movementTypeFilterProvider.notifier)
                            .select(isSelected ? type : null),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ref
                    .watch(movementsProvider)
                    .when(
                      skipLoadingOnReload: true,
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => MessageView(
                        icon: Icons.error_outline,
                        title: 'Could not load stock movements',
                        message: 'Something went wrong reading saved data.',
                        actionLabel: 'Try again',
                        onAction: () => ref.invalidate(movementsProvider),
                      ),
                      data: (movements) => movements.isEmpty
                          ? MessageView(
                              icon: Icons.swap_vert,
                              title: selected == null
                                  ? 'No stock movements yet'
                                  : 'No matching movements',
                              message:
                                  'Received, issued and adjusted stock '
                                  'appears here.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xxxl * 2,
                              ),
                              itemCount: movements.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, index) => MovementTile(
                                key: ValueKey(movements[index].id),
                                movement: movements[index],
                              ),
                            ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
