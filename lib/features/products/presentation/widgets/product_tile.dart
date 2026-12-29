import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/product_entity.dart';
import 'product_thumbnail.dart';
import 'stock_gauge.dart';
import 'stock_level_text.dart';

class ProductTile extends StatelessWidget {
  static const double _stockWidth = 80;

  final ProductEntity product;
  final VoidCallback onTap;

  const ProductTile({required this.product, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            ProductThumbnail(
              url: product.thumbnailUrl,
              size: AppSpacing.xxxl + AppSpacing.xs,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: context.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xxxs),
                  Text(
                    product.sku,
                    style: context.textTheme.bodySmall
                        ?.merge(AppTypography.code)
                        .copyWith(color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.xxxs),
                  Text(
                    Money.format(product.priceMinor),
                    style: context.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: _stockWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${product.stockQuantity}',
                    semanticsLabel: '${product.stockQuantity} on hand',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  StockGauge(product: product),
                  if (product.stockLevel != StockLevel.inStock) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    StockLevelText(level: product.stockLevel),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
