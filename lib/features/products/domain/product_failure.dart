sealed class ProductFailure implements Exception {
  final String message;
  const ProductFailure(this.message);

  @override
  String toString() => message;
}

class DuplicateSkuFailure extends ProductFailure {
  const DuplicateSkuFailure(String sku)
    : super('Another product already uses SKU "$sku".');
}

class ProductMissingFailure extends ProductFailure {
  const ProductMissingFailure() : super('This product no longer exists.');
}

class ProductSyncFailure extends ProductFailure {
  const ProductSyncFailure([
    super.message = 'Could not refresh products. Please try again.',
  ]);
}

class ProductStorageFailure extends ProductFailure {
  const ProductStorageFailure()
    : super('Could not save your changes on this device.');
}
