import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/product_query.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/product_providers.dart';
import 'stock_badge.dart';

class ProductFilterBar extends ConsumerStatefulWidget {
  const ProductFilterBar({super.key});

  @override
  ConsumerState<ProductFilterBar> createState() => _ProductFilterBarState();
}

class _ProductFilterBarState extends ConsumerState<ProductFilterBar> {
  late final _searchController = TextEditingController(
    text: ref.read(productFilterProvider).search,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(productFilterProvider);
    final notifier = ref.read(productFilterProvider.notifier);
    final categories =
        ref.watch(categoriesProvider).value ?? const <CategoryEntity>[];

    ref.listen(productFilterProvider.select((f) => f.search), (_, search) {
      if (search != _searchController.text) _searchController.text = search;
    });

    return Column(
      children: [
        Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: notifier.setSearch,
            decoration: InputDecoration(
              hintText: 'Search name, SKU or barcode',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: filter.search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () => notifier.setSearch(''),
                    ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<int?>(
                  value: categories.any((c) => c.id == filter.categoryId)
                      ? filter.categoryId
                      : null,
                  onChanged: notifier.setCategory,
                  items: [
                    const DropdownMenuItem(child: Text('All categories')),
                    for (final category in categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                ),
              ),
              for (final level in StockLevel.values)
                FilterChip(
                  label: Text(level.label),
                  selected: filter.stockLevel == level,
                  onSelected: (selected) =>
                      notifier.setStockLevel(selected ? level : null),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
