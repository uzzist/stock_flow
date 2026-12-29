import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../../../core/database/product_query.dart';
import '../../../../core/network/network_providers.dart';
import '../../data/datasources/product_local_datasource.dart';
import '../../data/datasources/product_remote_datasource.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/product_filter.dart';
import '../../domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepositoryImpl(
    ProductRemoteDatasourceImpl(ref.watch(dioClientProvider)),
    ProductLocalDatasource(ref.watch(appDatabaseProvider)),
  ),
);

class ProductFilterNotifier extends Notifier<ProductFilter> {
  @override
  ProductFilter build() => const ProductFilter();

  void setSearch(String value) => state = state.copyWith(search: value);
  void setCategory(int? id) => state = state.copyWith(categoryId: id);
  void setStockLevel(StockLevel? level) =>
      state = state.copyWith(stockLevel: level);
  void setSort(ProductSort sort) => state = state.copyWith(sort: sort);

  void clear() => state = ProductFilter(sort: state.sort);
}

final productFilterProvider =
    NotifierProvider<ProductFilterNotifier, ProductFilter>(
      ProductFilterNotifier.new,
    );

final productsProvider = StreamProvider.autoDispose<List<ProductEntity>>(
  (ref) => ref
      .watch(productRepositoryProvider)
      .watchProducts(ref.watch(productFilterProvider)),
);

final allProductsProvider = StreamProvider.autoDispose<List<ProductEntity>>(
  (ref) =>
      ref.watch(productRepositoryProvider).watchProducts(const ProductFilter()),
);

final productProvider = StreamProvider.autoDispose.family<ProductEntity?, int>(
  (ref, id) => ref.watch(productRepositoryProvider).watchProduct(id),
);

final categoriesProvider = StreamProvider.autoDispose<List<CategoryEntity>>(
  (ref) => ref.watch(productRepositoryProvider).watchCategories(),
);

class ProductSyncNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() => ref.watch(productRepositoryProvider).refresh();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(ref.read(productRepositoryProvider).refresh);
  }
}

final productSyncProvider = AsyncNotifierProvider<ProductSyncNotifier, void>(
  ProductSyncNotifier.new,
);

class ProductEditor extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save(ProductDraft draft, {int? id}) => _run(
    (repository) =>
        id == null ? repository.create(draft) : repository.update(id, draft),
  );

  Future<bool> delete(int id) => _run((repository) => repository.delete(id));

  Future<bool> _run(Future<void> Function(ProductRepository) action) async {
    // Stay alive until the write finishes, even if the page closes.
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();
      state = await AsyncValue.guard(
        () => action(ref.read(productRepositoryProvider)),
      );
      return !state.hasError;
    } finally {
      link.close();
    }
  }
}

final productEditorProvider =
    AsyncNotifierProvider.autoDispose<ProductEditor, void>(ProductEditor.new);
