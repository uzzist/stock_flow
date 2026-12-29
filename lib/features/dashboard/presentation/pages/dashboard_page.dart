import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../inventory/presentation/widgets/movement_actions.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_sync_status.dart';
import '../../../products/presentation/widgets/product_tile.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/inventory_value_card.dart';
import '../widgets/stock_health_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static const double _maxContentWidth = 960;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Column(
        children: [
          const ProductSyncStatus(),
          Expanded(
            child: ref
                .watch(dashboardSummaryProvider)
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => MessageView(
                    icon: Icons.error_outline,
                    title: 'Could not load the dashboard',
                    message: 'Something went wrong reading the saved data.',
                    actionLabel: 'Try again',
                    onAction: () => ref.invalidate(allProductsProvider),
                  ),
                  data: (summary) => RefreshIndicator(
                    onRefresh: ref.read(productSyncProvider.notifier).refresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: AppSpacing.paddingVerticalMd,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _maxContentWidth,
                          ),
                          child: _DashboardContent(summary: summary),
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  static const double _twoColumnWidth = 720;

  final DashboardSummary summary;

  const _DashboardContent({required this.summary});

  @override
  Widget build(BuildContext context) {
    final health = StockHealthCard(summary: summary);
    final value = InventoryValueCard(summary: summary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: MovementActions(),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: LayoutBuilder(
            builder: (_, constraints) => constraints.maxWidth >= _twoColumnWidth
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(flex: 3, child: health),
                      Expanded(flex: 2, child: value),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: [health, value],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: Text('Restock first', style: context.textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (summary.needsAttention.isEmpty)
          Padding(
            padding: AppSpacing.paddingHorizontalMd,
            child: Text(
              'Every product is above its reorder level',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        for (final product in summary.needsAttention)
          ProductTile(
            product: product,
            onTap: () => context.goNamed(
              AppRoutes.productDetailsName,
              pathParameters: {'id': '${product.id}'},
            ),
          ),
      ],
    );
  }
}
