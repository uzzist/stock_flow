import 'package:drift/drift.dart';

enum SyncEntityType { product, category, supplier, inventoryTransaction }

enum SyncOperation { create, update, delete }

enum SyncStatus { pending, inProgress, failed }

/// Outbox of local writes waiting to reach the server, replayed in id order.
/// Entries are deleted once the server has accepted them.
@DataClassName('SyncQueueRow')
@TableIndex(name: 'sync_queue_status', columns: {#status, #id})
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => textEnum<SyncEntityType>()();

  /// Local id of the affected row. Not a foreign key, because the entry may
  /// refer to any of several tables.
  IntColumn get entityId => integer()();
  TextColumn get operation => textEnum<SyncOperation>()();

  /// JSON request body.
  TextColumn get payload => text()();
  TextColumn get status =>
      textEnum<SyncStatus>().withDefault(Constant(SyncStatus.pending.name))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => const [
    "CHECK (entity_type IN "
        "('product', 'category', 'supplier', 'inventoryTransaction'))",
    "CHECK (operation IN ('create', 'update', 'delete'))",
    "CHECK (status IN ('pending', 'inProgress', 'failed'))",
  ];

  @override
  bool get isStrict => true;
}
