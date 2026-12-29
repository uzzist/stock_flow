import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_card.dart';
import '../../../products/presentation/widgets/product_sync_status.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/kpi_grid.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static const double _maxContentWidth = 960;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userName = ref.watch(authNotifierProvider).value?.name;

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
                      padding: AppSpacing.paddingMd,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _maxContentWidth,
                          ),
                          child: _DashboardContent(
                            summary: summary,
                            userName: userName,
                          ),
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
  final DashboardSummary summary;
  final String? userName;

  const _DashboardContent({required this.summary, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userName case final name?) ...[
          Text('Welcome back, $name', style: context.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
        ],
        KpiGrid(summary: summary),
        const SizedBox(height: AppSpacing.lg),
        Text('Needs attention', style: context.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (summary.needsAttention.isEmpty)
          Text(
            'Every product is above its reorder level.',
            style: context.textTheme.bodyMedium,
          ),
        for (final product in summary.needsAttention)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: ProductCard(
              product: product,
              onTap: () => context.goNamed(
                AppRoutes.productDetailsName,
                pathParameters: {'id': '${product.id}'},
              ),
            ),
          ),
      ],
    );
  }
}
