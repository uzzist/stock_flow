/// Thrown when a stock movement targets a missing or deleted product.
class ProductNotFoundException implements Exception {
  final int productId;

  const ProductNotFoundException(this.productId);

  @override
  String toString() => 'Product $productId was not found.';
}

/// Thrown when a stock movement would take the on-hand quantity below zero.
class InsufficientStockException implements Exception {
  final int available;
  final int requested;

  const InsufficientStockException({
    required this.available,
    required this.requested,
  });

  @override
  String toString() =>
      'Insufficient stock: requested $requested, available $available.';
}
