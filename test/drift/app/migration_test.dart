import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/database/app_database.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('v1 databases upgrade to v2 and keep their products', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO products '
      '(sku, name, price_minor, stock_quantity, created_at, updated_at) '
      "VALUES ('BOX-1', 'Box', 250, 7, '2026-01-01T00:00:00.000Z', "
      "'2026-01-01T00:00:00.000Z')",
    );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final product = (await db.productsDao.watchProducts().first).single;
    expect(product.name, 'Box');
    expect(product.stockQuantity, 7);
    expect(product.remoteUpdatedAt, isNull);
  });
}
