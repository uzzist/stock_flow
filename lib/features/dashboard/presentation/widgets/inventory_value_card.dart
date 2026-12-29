import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/dashboard_summary.dart';

class InventoryValueCard extends StatelessWidget {
  final DashboardSummary summary;

  const InventoryValueCard({required this.summary, super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: AppSpacing.paddingMd,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock value',
              style: context.textTheme.labelLarge?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.xxs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                Money.format(summary.stockValueMinor),
                style: context.textTheme.headlineMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFigures,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (final (label, count) in [
                  ('Products', summary.totalProducts),
                  ('Categories', summary.categories),
                  ('Suppliers', summary.suppliers),
                ])
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$count', style: context.textTheme.titleMedium),
                          Text(
                            label,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
