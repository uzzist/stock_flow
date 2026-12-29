import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../domain/entities/dashboard_summary.dart';
import 'kpi_card.dart';

class KpiGrid extends ConsumerWidget {
  final DashboardSummary summary;

  const KpiGrid({required this.summary, super.key});

  static const double _threeColumnWidth = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openProducts([StockLevel? level]) {
      ref.read(productFilterProvider.notifier)
        ..clear()
        ..setStockLevel(level);
      context.goNamed(AppRoutes.productsName);
    }

    final cards = [
      KpiCard(
        label: 'Total products',
        value: '${summary.totalProducts}',
        icon: Icons.inventory_2_outlined,
        onTap: openProducts,
      ),
      KpiCard(
        label: 'Stock value',
        value: Money.format(summary.stockValueMinor),
        icon: Icons.payments_outlined,
      ),
      KpiCard(
        label: 'Low stock',
        value: '${summary.lowStock}',
        icon: Icons.warning_amber_rounded,
        iconColor: context.semanticColors.warning,
        onTap: () => openProducts(StockLevel.low),
      ),
      KpiCard(
        label: 'Out of stock',
        value: '${summary.outOfStock}',
        icon: Icons.remove_shopping_cart_outlined,
        iconColor: context.semanticColors.error,
        onTap: () => openProducts(StockLevel.out),
      ),
      KpiCard(
        label: 'Categories',
        value: '${summary.categories}',
        icon: Icons.category_outlined,
      ),
      KpiCard(
        label: 'Suppliers',
        value: '${summary.suppliers}',
        icon: Icons.local_shipping_outlined,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= _threeColumnWidth ? 3 : 2;
        final width =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final card in cards)
              SizedBox(width: width.floorToDouble(), child: card),
          ],
        );
      },
    );
  }
}
