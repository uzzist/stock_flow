import 'package:drift/drift.dart';

import 'categories.dart';
import 'suppliers.dart';
import 'table_mixins.dart';

/// Products are soft-deleted so their stock history stays intact; a SKU only
/// has to be unique among products that are still active.
@DataClassName('ProductRow')
@TableIndex.sql(
  'CREATE UNIQUE INDEX products_active_sku ON products (sku) '
  'WHERE deleted_at IS NULL',
)
@TableIndex(name: 'products_category', columns: {#categoryId})
@TableIndex(name: 'products_supplier', columns: {#supplierId})
class Products extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();

  /// Server id; null until a locally created product has been synced.
  IntColumn get remoteId => integer().nullable().unique()();
  TextColumn get sku => text().withLength(min: 1)();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get categoryId => integer().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get supplierId => integer().nullable().references(
    Suppliers,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Price in minor currency units (cents), never a floating-point amount.
  IntColumn get priceMinor => integer()();

  /// On-hand quantity. After creation this only changes together with a row in
  /// the stock ledger; see `InventoryTransactionsDao.recordMovement`.
  IntColumn get stockQuantity => integer().withDefault(const Constant(0))();

  /// The product counts as low on stock at or below this quantity.
  IntColumn get reorderLevel => integer().withDefault(const Constant(10))();
  TextColumn get barcode => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => const [
    'CHECK (price_minor >= 0)',
    'CHECK (stock_quantity >= 0)',
    'CHECK (reorder_level >= 0)',
  ];

  @override
  bool get isStrict => true;
}
