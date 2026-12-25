import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/message_view.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/product_providers.dart';
import '../widgets/product_card.dart';
import '../widgets/product_filter_bar.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});

  static const double _maxContentWidth = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sort = ref.watch(productFilterProvider.select((f) => f.sort));
    final sync = ref.watch(productSyncProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            tooltip: 'Refresh products',
            icon: const Icon(Icons.refresh),
            onPressed: sync.isLoading
                ? null
                : ref.read(productSyncProvider.notifier).refresh,
          ),
          PopupMenuButton<ProductSort>(
            tooltip: 'Sort products',
            icon: const Icon(Icons.sort),
            initialValue: sort,
            onSelected: ref.read(productFilterProvider.notifier).setSort,
            itemBuilder: (_) => [
              for (final option in ProductSort.values)
                PopupMenuItem(value: option, child: Text(_sortLabel(option))),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goNamed(AppRoutes.productCreateName),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: const Column(
            children: [
              ProductFilterBar(),
              _SyncStatus(),
              Expanded(child: _ProductList()),
            ],
          ),
        ),
      ),
    );
  }

  static String _sortLabel(ProductSort sort) => switch (sort) {
    ProductSort.name => 'Name',
    ProductSort.priceAscending => 'Price: low to high',
    ProductSort.priceDescending => 'Price: high to low',
    ProductSort.stock => 'Stock: low to high',
    ProductSort.newest => 'Newest first',
  };
}

class _SyncStatus extends ConsumerWidget {
  const _SyncStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(productSyncProvider);
    if (sync.isLoading) return const LinearProgressIndicator();
    if (!sync.hasError) return const SizedBox.shrink();
    return Padding(
      padding: AppSpacing.paddingHorizontalMd,
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: context.semanticColors.warning),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Showing saved products. ${sync.error}',
              style: context.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductList extends ConsumerWidget {
  const _ProductList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(productsProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => MessageView(
            icon: Icons.error_outline,
            title: 'Could not load products',
            message: 'Something went wrong reading the saved products.',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(productsProvider),
          ),
          data: (products) => products.isEmpty
              ? const _EmptyProducts()
              : _buildList(context, ref, products),
        );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<ProductEntity> products,
  ) {
    return RefreshIndicator(
      onRefresh: ref.read(productSyncProvider.notifier).refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.xxxl * 2,
        ),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            key: ValueKey(product.id),
            product: product,
            onTap: () => context.goNamed(
              AppRoutes.productDetailsName,
              pathParameters: {'id': '${product.id}'},
            ),
          );
        },
      ),
    );
  }
}

class _EmptyProducts extends ConsumerWidget {
  const _EmptyProducts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFiltered = ref.watch(
      productFilterProvider.select((f) => f.isActive),
    );
    if (isFiltered) {
      return MessageView(
        icon: Icons.search_off,
        title: 'No matching products',
        message: 'Try a different search or remove some filters.',
        actionLabel: 'Clear filters',
        onAction: ref.read(productFilterProvider.notifier).clear,
      );
    }
    if (ref.watch(productSyncProvider).isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return MessageView(
      icon: Icons.inventory_2_outlined,
      title: 'No products yet',
      message: 'Add a product, or refresh to load them from the server.',
      actionLabel: 'Refresh',
      onAction: ref.read(productSyncProvider.notifier).refresh,
    );
  }
}
