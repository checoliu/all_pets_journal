sealed class AppPersistenceException implements Exception {
  const AppPersistenceException(this.code, this.message, {this.cause});

  final String code;
  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType($code): $message';
}

final class DatabaseOpenException extends AppPersistenceException {
  const DatabaseOpenException({
    Object? cause,
    String code = 'database_open_failed',
    String message = '本地数据库暂时无法打开',
  }) : super(code, message, cause: cause);
}

final class DataMappingException extends AppPersistenceException {
  const DataMappingException({
    Object? cause,
    String code = 'data_mapping_failed',
    String message = '本地数据格式无法识别',
  }) : super(code, message, cause: cause);
}

final class RepositoryWriteException extends AppPersistenceException {
  const RepositoryWriteException({
    Object? cause,
    String code = 'repository_write_failed',
    String message = '本地数据写入失败',
  }) : super(code, message, cause: cause);
}

final class DatabaseRecoveryException extends AppPersistenceException {
  const DatabaseRecoveryException({
    Object? cause,
    String code = 'database_recovery_failed',
    String message = '本地数据库恢复失败',
  }) : super(code, message, cause: cause);
}
