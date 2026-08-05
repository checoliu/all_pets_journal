import 'database_backup_service_stub.dart'
    if (dart.library.io) 'database_backup_service_io.dart'
    if (dart.library.js_interop) 'database_backup_service_web.dart'
    as implementation;

class DatabaseBackupResult {
  const DatabaseBackupResult({
    required this.supported,
    this.localPath,
    this.message,
  });

  final bool supported;
  final String? localPath;
  final String? message;
}

abstract interface class DatabaseBackupService {
  Future<String> resolveNativeDatabasePath();

  Future<DatabaseBackupResult> createDiagnosticBackup();

  Future<void> deleteDatabase();
}

DatabaseBackupService createDatabaseBackupService() =>
    implementation.createDatabaseBackupService();

final DatabaseBackupService defaultDatabaseBackupService =
    createDatabaseBackupService();
