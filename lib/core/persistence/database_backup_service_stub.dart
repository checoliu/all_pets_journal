import 'database_backup_service.dart';

DatabaseBackupService createDatabaseBackupService() =>
    const _UnsupportedDatabaseBackupService();

class _UnsupportedDatabaseBackupService implements DatabaseBackupService {
  const _UnsupportedDatabaseBackupService();

  @override
  Future<String> resolveNativeDatabasePath() {
    throw UnsupportedError('当前平台没有文件数据库路径');
  }

  @override
  Future<DatabaseBackupResult> createDiagnosticBackup() async {
    return const DatabaseBackupResult(
      supported: false,
      message: '当前平台不支持创建文件诊断副本',
    );
  }

  @override
  Future<void> deleteDatabase() async {}
}
