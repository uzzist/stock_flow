import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../inventory/domain/entities/stock_movement.dart';
import '../../../inventory/presentation/providers/inventory_providers.dart';
import '../../../inventory/presentation/widgets/movement_tile.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/product_providers.dart';
import '../widgets/product_thumbnail.dart';
import '../widgets/stock_badge.dart';

class ProductDetailsPage extends ConsumerWidget {
  final int? productId;

  const ProductDetailsPage({required this.productId, super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ProductEntity product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('"${product.name}" will be removed from your products.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final deleted = await ref
        .read(productEditorProvider.notifier)
        .delete(product.id);
    if (!context.mounted) return;
    if (deleted) {
      context.goNamed(AppRoutes.productsName);
    } else {
      final error = ref.read(productEditorProvider).error;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = productId;
    final product = id == null
        ? const AsyncData<ProductEntity?>(null)
        : ref.watch(productProvider(id));
    final loaded = product.value;
    final isBusy = ref.watch(productEditorProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          if (loaded != null) ...[
            IconButton(
              tooltip: 'Edit product',
              icon: const Icon(Icons.edit_outlined),
              onPressed: isBusy
                  ? null
                  : () => context.goNamed(
                      AppRoutes.productEditName,
                      pathParameters: {'id': '${loaded.id}'},
                    ),
            ),
            IconButton(
              tooltip: 'Delete product',
              icon: const Icon(Icons.delete_outline),
              onPressed: isBusy
                  ? null
                  : () => _confirmDelete(context, ref, loaded),
            ),
          ],
        ],
      ),
      body: product.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => MessageView(
          icon: Icons.error_outline,
          title: 'Could not load this product',
          message: 'Something went wrong reading the saved product.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(productProvider),
        ),
        data: (product) => product == null
            ? const MessageView(
                icon: Icons.search_off,
                title: 'Product not found',
                message: 'It may have been deleted.',
              )
            : _ProductDetails(product: product),
      ),
    );
  }
}

class _ProductDetails extends ConsumerWidget {
  final ProductEntity product;

  const _ProductDetails({required this.product});

  static const double _maxContentWidth = 640;
  static const double _imageSize = 160;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryEntity>[];
    final category = categories
        .where((c) => c.id == product.categoryId)
        .firstOrNull;

    final movements =
        ref.watch(productMovementsProvider(product.id)).value ??
        const <StockMovement>[];

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppSpacing.paddingMd,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ProductThumbnail(
                    url: product.thumbnailUrl,
                    size: _imageSize,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(product.name, style: context.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  Money.format(product.priceMinor),
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                StockBadge(level: product.stockLevel),
                if (product.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    product.description,
                    style: context.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                _DetailRow(label: 'SKU', value: product.sku),
                _DetailRow(
                  label: 'Category',
                  value: category?.name ?? 'Uncategorized',
                ),
                _DetailRow(label: 'On hand', value: '${product.stockQuantity}'),
                _DetailRow(
                  label: 'Reorder level',
                  value: '${product.reorderLevel}',
                ),
                if (product.barcode case final barcode?)
                  _DetailRow(label: 'Barcode', value: barcode),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => context.pushNamed(
                    AppRoutes.recordMovementName,
                    queryParameters: {'productId': '${product.id}'},
                  ),
                  icon: const Icon(Icons.swap_vert),
                  label: const Text('Record movement'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Stock history', style: context.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                if (movements.isEmpty)
                  Text(
                    'No movements recorded yet.',
                    style: context.textTheme.bodyMedium,
                  ),
                for (final movement in movements)
                  MovementTile(movement: movement, showProduct: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: Text(value, style: context.textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}
