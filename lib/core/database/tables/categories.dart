import 'package:drift/drift.dart';

import 'table_mixins.dart';

@DataClassName('CategoryRow')
class Categories extends Table with Timestamps {
  IntColumn get id => integer().autoIncrement()();

  /// Stable identifier shared with the API, e.g. `mens-shirts`.
  TextColumn get slug => text().withLength(min: 1).unique()();
  TextColumn get name => text().withLength(min: 1)();

  @override
  bool get isStrict => true;
}
