import '../entities/category_entity.dart';
import '../entities/product_draft.dart';
import '../entities/product_entity.dart';
import '../entities/product_filter.dart';

abstract class ProductRepository {
  Stream<List<ProductEntity>> watchProducts(ProductFilter filter);

  Stream<ProductEntity?> watchProduct(int id);

  Future<List<ProductEntity>> findByCode(String code);

  Stream<List<CategoryEntity>> watchCategories();

  Future<void> refresh();

  Future<int> create(ProductDraft draft);

  Future<void> update(int id, ProductDraft draft);

  Future<void> delete(int id);
}
