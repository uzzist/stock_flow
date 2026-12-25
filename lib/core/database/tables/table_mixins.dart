import 'package:drift/drift.dart';

/// Creation and modification timestamps, always stored in UTC.
mixin Timestamps on Table {
  DateTimeColumn get createdAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(() => DateTime.now().toUtc())();
}
