import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/stock_level_text.dart';
import '../../domain/entities/dashboard_summary.dart';

class StockHealthCard extends ConsumerWidget {
  final DashboardSummary summary;

  const StockHealthCard({required this.summary, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = {
      StockLevel.inStock: summary.inStock,
      StockLevel.low: summary.lowStock,
      StockLevel.out: summary.outOfStock,
    };
    final toRestock = summary.lowStock + summary.outOfStock;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stock health',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(switch (toRestock) {
                  0 => 'Nothing to restock',
                  1 => '1 product to restock',
                  _ => '$toRestock products to restock',
                }, style: context.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                ExcludeSemantics(child: _HealthBar(counts: counts)),
              ],
            ),
          ),
          for (final MapEntry(key: level, value: count) in counts.entries)
            _HealthRow(
              level: level,
              count: count,
              onTap: () {
                ref.read(productFilterProvider.notifier)
                  ..clear()
                  ..setStockLevel(level);
                context.goNamed(AppRoutes.productsName);
              },
            ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _HealthBar extends StatelessWidget {
  static const double _height = 24;

  final Map<StockLevel, int> counts;

  const _HealthBar({required this.counts});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.borderSm,
      child: ColoredBox(
        color: context.colors.surfaceContainerHighest,
        child: SizedBox(
          height: _height,
          child: Row(
            spacing: AppSpacing.xxxs,
            children: [
              for (final MapEntry(key: level, value: count) in counts.entries)
                if (count > 0)
                  Expanded(
                    flex: count,
                    child: ColoredBox(
                      color: level.color(context),
                      child: const SizedBox.expand(),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthRow extends StatelessWidget {
  static const double _swatchSize = 12;

  final StockLevel level;
  final int count;
  final VoidCallback onTap;

  const _HealthRow({
    required this.level,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.xxxl),
        child: Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: level.color(context),
                  borderRadius: AppRadius.borderXs,
                ),
                child: const SizedBox.square(dimension: _swatchSize),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(level.label, style: context.textTheme.bodyLarge),
              ),
              Text(
                '$count',
                style: context.textTheme.titleMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFigures,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
