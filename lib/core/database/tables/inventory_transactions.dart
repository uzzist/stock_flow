import 'package:drift/drift.dart';

import 'products.dart';

enum StockMovementType { receive, issue, adjustment }

/// Append-only stock ledger. Triggers in `ledger_triggers.drift` reject
/// updates and deletes, so a mistake is corrected with a new adjustment.
@DataClassName('InventoryTransactionRow')
@TableIndex(name: 'inventory_transactions_product', columns: {#productId, #id})
class InventoryTransactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.restrict)();
  TextColumn get type => textEnum<StockMovementType>()();

  /// Signed change: positive adds stock, negative removes it.
  IntColumn get quantityDelta => integer()();

  /// On-hand quantity immediately after this movement.
  IntColumn get stockAfter => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();

  @override
  List<String> get customConstraints => const [
    'CHECK (stock_after >= 0)',
    "CHECK ((type = 'receive' AND quantity_delta > 0) "
        "OR (type = 'issue' AND quantity_delta < 0) "
        "OR (type = 'adjustment' AND quantity_delta <> 0))",
  ];

  @override
  bool get isStrict => true;
}
