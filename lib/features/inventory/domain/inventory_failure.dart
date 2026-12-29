sealed class InventoryFailure implements Exception {
  final String message;
  const InventoryFailure(this.message);

  @override
  String toString() => message;
}

class NotEnoughStockFailure extends InventoryFailure {
  const NotEnoughStockFailure(int available)
    : super('Only $available on hand. Enter a smaller quantity.');
}

class ProductUnavailableFailure extends InventoryFailure {
  const ProductUnavailableFailure() : super('This product no longer exists.');
}

class InventoryStorageFailure extends InventoryFailure {
  const InventoryStorageFailure()
    : super('Could not save this movement on this device.');
}
