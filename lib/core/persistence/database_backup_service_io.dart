import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'database_backup_service.dart';
import 'database_constants.dart';

DatabaseBackupService createDatabaseBackupService() =>
    IoDatabaseBackupService();

typedef ApplicationSupportDirectoryResolver = Future<Directory> Function();

class IoDatabaseBackupService implements DatabaseBackupService {
  IoDatabaseBackupService({
    ApplicationSupportDirectoryResolver? applicationSupportDirectory,
  }) : _applicationSupportDirectory =
           applicationSupportDirectory ?? getApplicationSupportDirectory;

  final ApplicationSupportDirectoryResolver _applicationSupportDirectory;

  Future<Directory> _supportDirectory() async {
    final directory = await _applicationSupportDirectory();
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  @override
  Future<String> resolveNativeDatabasePath() async {
    final directory = await _supportDirectory();
    return '${directory.path}${Platform.pathSeparator}$appDatabaseFileName';
  }

  @override
  Future<DatabaseBackupResult> createDiagnosticBackup() async {
    final source = File(await resolveNativeDatabasePath());
    if (!await source.exists()) {
      return const DatabaseBackupResult(
        supported: true,
        message: '未找到可复制的本地数据库文件',
      );
    }
    final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(
      ':',
      '-',
    );
    final supportDirectory = await _supportDirectory();
    final backupDirectory = Directory(
      '${supportDirectory.path}${Platform.pathSeparator}'
      '$databaseBackupDirectoryName',
    );
    await backupDirectory.create(recursive: true);
    final target = File(
      '${backupDirectory.path}${Platform.pathSeparator}'
      '$appDatabaseFileName.diagnostic-$timestamp',
    );
    await source.copy(target.path);
    return DatabaseBackupResult(
      supported: true,
      localPath: target.path,
      message: '已在本机保留诊断副本',
    );
  }

  @override
  Future<void> deleteDatabase() async {
    final path = await resolveNativeDatabasePath();
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('$path$suffix');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
