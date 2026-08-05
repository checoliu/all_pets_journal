import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import 'database_backup_service.dart';
import 'database_constants.dart';
import 'web_database_storage_diagnostics.dart';

DatabaseConnection openAppDatabaseConnection() {
  return driftDatabase(
    name: appDatabaseName,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.dart.js'),
      onResult: (result) {
        final implementation = result.chosenImplementation.name;
        webDatabaseStorageDiagnostics.record(
          implementationName: implementation,
          missingFeatures: result.missingFeatures.map(
            (feature) => feature.name,
          ),
        );
        debugPrint('Drift Web storage implementation: $implementation');
      },
    ),
    native: DriftNativeOptions(
      databasePath: defaultDatabaseBackupService.resolveNativeDatabasePath,
    ),
  );
}
