import 'package:drift/wasm.dart';

import 'database_backup_service.dart';
import 'database_constants.dart';

DatabaseBackupService createDatabaseBackupService() =>
    const _WebDatabaseBackupService();

class _WebDatabaseBackupService implements DatabaseBackupService {
  const _WebDatabaseBackupService();

  static final Uri _sqlite = Uri.parse('sqlite3.wasm');
  static final Uri _worker = Uri.parse('drift_worker.dart.js');

  @override
  Future<String> resolveNativeDatabasePath() {
    throw UnsupportedError('Web 数据库存储在浏览器私有存储中');
  }

  @override
  Future<DatabaseBackupResult> createDiagnosticBackup() async {
    return const DatabaseBackupResult(
      supported: false,
      message: 'Web 版无法复制为本机文件；重建前不会伪装已经备份。',
    );
  }

  @override
  Future<void> deleteDatabase() async {
    final result = await WasmDatabase.probe(
      sqlite3Uri: _sqlite,
      driftWorkerUri: _worker,
      databaseName: appDatabaseName,
    );
    for (final database in result.existingDatabases) {
      if (database.$2 == appDatabaseName) {
        await result.deleteDatabase(database);
      }
    }
  }
}
