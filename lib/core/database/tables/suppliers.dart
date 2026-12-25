import 'package:drift/drift.dart';

import 'table_mixins.dart';

@DataClassName('SupplierRow')
class Suppliers extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1).unique()();
  TextColumn get contactName => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();

  @override
  bool get isStrict => true;
}
