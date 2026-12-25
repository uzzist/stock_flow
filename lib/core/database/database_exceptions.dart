class ProductNotFoundException implements Exception {
  final int productId;

  const ProductNotFoundException(this.productId);

  @override
  String toString() => 'Product $productId was not found.';
}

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
