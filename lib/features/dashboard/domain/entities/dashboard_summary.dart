import '../../../../core/database/product_query.dart';
import '../../../products/domain/entities/product_entity.dart';

class DashboardSummary {
  final int totalProducts;
  final int lowStock;
  final int outOfStock;
  final int stockValueMinor;
  final int categories;
  final int suppliers;
  final List<ProductEntity> needsAttention;

  const DashboardSummary({
    required this.totalProducts,
    required this.lowStock,
    required this.outOfStock,
    required this.stockValueMinor,
    required this.categories,
    required this.suppliers,
    required this.needsAttention,
  });

  int get inStock => totalProducts - lowStock - outOfStock;

  factory DashboardSummary.from({
    required List<ProductEntity> products,
    required int categories,
    required int suppliers,
    int attentionLimit = 5,
  }) {
    final attention =
        products.where((p) => p.stockLevel != StockLevel.inStock).toList()
          ..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
    final outOfStock = attention
        .where((p) => p.stockLevel == StockLevel.out)
        .length;

    return DashboardSummary(
      totalProducts: products.length,
      lowStock: attention.length - outOfStock,
      outOfStock: outOfStock,
      stockValueMinor: products.fold(
        0,
        (total, p) => total + p.priceMinor * p.stockQuantity,
      ),
      categories: categories,
      suppliers: suppliers,
      needsAttention: attention.take(attentionLimit).toList(),
    );
  }
}
