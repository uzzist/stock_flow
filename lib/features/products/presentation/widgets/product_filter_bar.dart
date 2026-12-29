import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/product_query.dart';
import '../../../scanner/presentation/widgets/scan_button.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/product_providers.dart';
import 'stock_level_text.dart';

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

  Future<void> _openScanned(String code) async {
    final matches = await ref.read(productRepositoryProvider).findByCode(code);
    if (!mounted) return;

    if (matches.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('No product has the code $code'),
            action: SnackBarAction(
              label: 'Add product',
              onPressed: () => context.goNamed(
                AppRoutes.productCreateName,
                queryParameters: {'barcode': code},
              ),
            ),
          ),
        );
    } else if (matches.length == 1) {
      context.goNamed(
        AppRoutes.productDetailsName,
        pathParameters: {'id': '${matches.single.id}'},
      );
    } else {
      ref.read(productFilterProvider.notifier)
        ..clear()
        ..setSearch(code);
    }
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppSpacing.paddingHorizontalMd,
          child: SearchBar(
            controller: _searchController,
            hintText: 'Search name, SKU or barcode',
            textInputAction: TextInputAction.search,
            onChanged: notifier.setSearch,
            leading: const Padding(
              padding: EdgeInsets.only(left: AppSpacing.xs),
              child: Icon(Icons.search),
            ),
            trailing: [
              if (filter.search.isNotEmpty)
                IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close),
                  onPressed: () => notifier.setSearch(''),
                ),
              ScanButton(onScanned: _openScanned),
            ],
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
              _CategoryChip(
                categories: categories,
                selectedId: filter.categoryId,
                onSelected: notifier.setCategory,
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

class _CategoryChip extends StatelessWidget {
  static const double _menuHeight = 400;

  final List<CategoryEntity> categories;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  const _CategoryChip({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final selected = categories.where((c) => c.id == selectedId).firstOrNull;

    return MenuAnchor(
      style: const MenuStyle(
        maximumSize: WidgetStatePropertyAll(Size.fromHeight(_menuHeight)),
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: () => onSelected(null),
          child: const Text('All categories'),
        ),
        for (final category in categories)
          MenuItemButton(
            onPressed: () => onSelected(category.id),
            child: Text(category.name),
          ),
      ],
      builder: (_, controller, _) => FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected?.name ?? 'Category'),
            const SizedBox(width: AppSpacing.xxs),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        selected: selected != null,
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
