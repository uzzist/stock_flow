import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:stock_flow/features/products/domain/entities/product_entity.dart';

void main() {
  ProductEntity product(int id, {required int stock, int price = 100}) =>
      ProductEntity(
        id: id,
        sku: 'SKU-$id',
        name: 'Product $id',
        description: '',
        priceMinor: price,
        stockQuantity: stock,
        reorderLevel: 10,
      );

  test('counts stock levels and totals the stock value', () {
    final summary = DashboardSummary.from(
      products: [
        product(1, stock: 0),
        product(2, stock: 10, price: 250),
        product(3, stock: 11),
        product(4, stock: 1),
      ],
      categories: 3,
      suppliers: 2,
    );

    expect(summary.totalProducts, 4);
    expect(summary.outOfStock, 1);
    expect(summary.lowStock, 2);
    expect(summary.stockValueMinor, 2500 + 1100 + 100);
    expect([for (final p in summary.needsAttention) p.id], [1, 4, 2]);
  });

  test('limits the attention list without changing the counts', () {
    final summary = DashboardSummary.from(
      products: [for (var i = 0; i < 8; i++) product(i, stock: 0)],
      categories: 0,
      suppliers: 0,
    );

    expect(summary.outOfStock, 8);
    expect(summary.needsAttention, hasLength(5));
  });
}
