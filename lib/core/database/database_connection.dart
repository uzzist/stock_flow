import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

/// Opens the on-device database on a background isolate.
///
/// On the web this needs `sqlite3.wasm` and `drift_worker.js` in `web/`; see
/// https://drift.simonbinder.eu/platforms/web/.
QueryExecutor openDatabaseConnection() {
  return driftDatabase(
    name: 'stock_flow',
    native: DriftNativeOptions(
      // Internal app data, so not the user-visible documents folder.
      databaseDirectory: getApplicationSupportDirectory,
      setup: (db) {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = FULL');
        db.execute('PRAGMA busy_timeout = 5000');
      },
    ),
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
