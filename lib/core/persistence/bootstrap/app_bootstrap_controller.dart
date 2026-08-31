import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database_backup_service.dart';
import '../database_exceptions.dart';
import '../local_data_clear_service.dart';
import '../persistence_providers.dart';
import 'app_bootstrap_state.dart';
import 'example_data_import_service.dart';

class AppBootstrapController extends Notifier<AppBootstrapState> {
  bool _isRunning = false;

  @override
  AppBootstrapState build() {
    scheduleMicrotask(initialize);
    return const AppBootstrapState.loading();
  }

  Future<void> initialize() async {
    if (_isRunning) {
      return;
    }
    _isRunning = true;
    state = const AppBootstrapState.loading();
    try {
      final database = ref.read(appDatabaseProvider);
      await database.verifyOpen();
      if (ref.read(webDatabaseStorageDiagnosticsProvider).isInMemory) {
        state = const AppBootstrapState(
          status: AppBootstrapStatus.fatalError,
          message: '当前浏览器只能使用临时内存数据库，刷新后数据会丢失。请更换支持 OPFS 或 IndexedDB 的浏览器环境。',
        );
        return;
      }
      await _repairPreferences();
      final petCount = await ref.read(petRepositoryProvider).countPets();
      state = petCount == 0
          ? const AppBootstrapState.empty()
          : const AppBootstrapState.ready();
    } on Object catch (error) {
      state = AppBootstrapState(
        status: AppBootstrapStatus.recoveryRequired,
        message: _safeOpenMessage(error),
        recoveryAttempts: state.recoveryAttempts,
      );
    } finally {
      _isRunning = false;
    }
  }

  Future<void> retry() async {
    if (_isRunning) {
      return;
    }
    await _closeAndInvalidateDatabase();
    await initialize();
  }

  Future<void> refreshAfterDataChange() async {
    final petCount = await ref.read(petRepositoryProvider).countPets();
    state = petCount == 0
        ? const AppBootstrapState.empty()
        : const AppBootstrapState.ready();
  }

  Future<bool> importExampleData() async {
    final database = ref.read(appDatabaseProvider);
    final imported = await ExampleDataImportService(
      database,
      ref.read(petRowMapperProvider),
      ref.read(userPreferenceRowMapperProvider),
    ).importExamples();
    await refreshAfterDataChange();
    return imported;
  }

  Future<LocalDataClearResult> clearLocalData() async {
    final result = await LocalDataClearService(
      ref.read(appDatabaseProvider),
      ref.read(mediaStorageServiceProvider),
    ).clear();
    await refreshAfterDataChange();
    return result;
  }

  Future<void> preserveDiagnosticAndRebuild() async {
    if (_isRunning) {
      return;
    }
    _isRunning = true;
    final nextAttempt = state.recoveryAttempts + 1;
    state = AppBootstrapState(
      status: AppBootstrapStatus.loading,
      recoveryAttempts: nextAttempt,
    );
    DatabaseBackupResult? backup;
    try {
      final database = ref.read(appDatabaseProvider);
      await database.close();
      final backupService = ref.read(databaseBackupServiceProvider);
      backup = await backupService.createDiagnosticBackup();
      await backupService.deleteDatabase();
      _invalidateDatabaseDependencies();
      final freshDatabase = ref.read(appDatabaseProvider);
      await freshDatabase.verifyOpen();
      await _repairPreferences();
      state = AppBootstrapState(
        status: AppBootstrapStatus.empty,
        recoveryAttempts: nextAttempt,
        diagnosticBackupPath: backup.localPath,
        webBackupUnavailable: !backup.supported,
        message: backup.message,
      );
    } on Object catch (error) {
      state = AppBootstrapState(
        status: AppBootstrapStatus.fatalError,
        message: _safeRecoveryMessage(error),
        recoveryAttempts: nextAttempt,
        diagnosticBackupPath: backup?.localPath,
        webBackupUnavailable: backup != null && !backup.supported,
      );
    } finally {
      _isRunning = false;
    }
  }

  Future<void> _repairPreferences() async {
    final petRepository = ref.read(petRepositoryProvider);
    final preferenceRepository = ref.read(userPreferenceRepositoryProvider);
    final pets = await petRepository.getAllPets();
    final preferences = await preferenceRepository.getPreferences();
    final currentIsValid =
        preferences.currentPetId != null &&
        pets.any((pet) => pet.id == preferences.currentPetId);
    if (!currentIsValid) {
      await preferenceRepository.updateCurrentPetId(
        pets.isEmpty ? null : pets.first.id,
      );
    }
  }

  Future<void> _closeAndInvalidateDatabase() async {
    try {
      await ref.read(appDatabaseProvider).close();
    } on Object {
      // 重试只关闭连接，不删除或覆盖用户数据。
    }
    _invalidateDatabaseDependencies();
  }

  void _invalidateDatabaseDependencies() {
    ref.invalidate(petRepositoryProvider);
    ref.invalidate(mediaAssetRepositoryProvider);
    ref.invalidate(petAvatarBytesProvider);
    ref.invalidate(userPreferenceRepositoryProvider);
    ref.invalidate(appMetadataRepositoryProvider);
    ref.invalidate(petsProvider);
    ref.invalidate(userPreferencesProvider);
    ref.invalidate(appDatabaseProvider);
  }

  static String _safeOpenMessage(Object error) {
    if (error is AppPersistenceException) {
      return error.message;
    }
    return '本地数据库无法打开。数据不会被自动删除，你可以重试或选择保留诊断副本后重建。';
  }

  static String _safeRecoveryMessage(Object error) {
    if (error is AppPersistenceException) {
      return error.message;
    }
    return '本地数据库重建失败，请再次重试或退出恢复。';
  }
}

final appBootstrapProvider =
    NotifierProvider<AppBootstrapController, AppBootstrapState>(
      AppBootstrapController.new,
    );
