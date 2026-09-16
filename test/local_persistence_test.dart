import 'dart:async';
import 'dart:io';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/bootstrap/app_bootstrap_controller.dart';
import 'package:all_pets_journal/core/persistence/bootstrap/app_bootstrap_state.dart';
import 'package:all_pets_journal/core/persistence/bootstrap/example_data_import_service.dart';
import 'package:all_pets_journal/core/persistence/database_backup_service.dart';
import 'package:all_pets_journal/core/persistence/database_backup_service_io.dart';
import 'package:all_pets_journal/core/persistence/database_constants.dart';
import 'package:all_pets_journal/core/persistence/database_reset_service.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_completion_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_task_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/reminder_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/user_preference_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/persistence_diagnostics.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/core/persistence/repositories/app_metadata_repository.dart';
import 'package:all_pets_journal/core/persistence/web_database_storage_diagnostics.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/features/care/data/drift_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/drift_care_task_repository.dart';
import 'package:all_pets_journal/features/pets/data/drift_media_asset_repository.dart';
import 'package:all_pets_journal/features/pets/data/drift_pet_repository.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service_io.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service_stub.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/records/data/drift_record_media_repository.dart';
import 'package:all_pets_journal/features/records/data/drift_record_repository.dart';
import 'package:all_pets_journal/features/records/services/record_media_service.dart';
import 'package:all_pets_journal/features/reminders/data/drift_reminder_repository.dart';
import 'package:all_pets_journal/models/care_completion.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/features/settings/data/drift_user_preference_repository.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:all_pets_journal/models/user_preferences.dart';
import 'package:all_pets_journal/models/weight_unit.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase _memoryDatabase() => AppDatabase(NativeDatabase.memory());

Pet _pet({
  String id = 'pet-persistence',
  String name = '本地伙伴',
  DateTime? updatedAt,
}) {
  final time = updatedAt ?? DateTime(2026, 7, 27, 10);
  return mockPets.first.copyWith(
    id: id,
    name: name,
    breed: '英短',
    breedDisplayName: '英短',
    currentMetric: '4.8 kg',
    weightValue: 4.8,
    weightUnit: WeightUnit.kg,
    createdAt: time,
    updatedAt: time,
  );
}

Future<AppBootstrapState> _waitForBootstrap(
  ProviderContainer container, {
  bool Function(AppBootstrapState state)? where,
}) async {
  final predicate =
      where ?? (state) => state.status != AppBootstrapStatus.loading;
  for (var attempt = 0; attempt < 300; attempt++) {
    final state = container.read(appBootstrapProvider);
    if (predicate(state)) {
      return state;
    }
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  throw StateError('Bootstrap 没有在测试等待窗口内完成');
}

Future<void> _pumpWithDatabase(
  WidgetTester tester,
  AppDatabase database, {
  String initialLocation = '/profile',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        mediaStorageServiceProvider.overrideWithValue(
          const UnsupportedMediaStorageService(),
        ),
      ],
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _disposeDatabaseApp(
  WidgetTester tester,
  AppDatabase database,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
  unawaited(database.close());
  await tester.pump(const Duration(milliseconds: 1));
}

class _FailingOpenDatabase extends AppDatabase {
  _FailingOpenDatabase() : super(NativeDatabase.memory());

  @override
  Future<void> verifyOpen() async {
    throw StateError('synthetic-open-failure');
  }
}

class _CountingBackupService implements DatabaseBackupService {
  int backupCalls = 0;
  int deleteCalls = 0;

  @override
  Future<DatabaseBackupResult> createDiagnosticBackup() async {
    backupCalls += 1;
    return const DatabaseBackupResult(
      supported: true,
      localPath: '/temporary/diagnostic-copy',
    );
  }

  @override
  Future<void> deleteDatabase() async {
    deleteCalls += 1;
  }

  @override
  Future<String> resolveNativeDatabasePath() async => '/temporary/database';
}

class _LoadingBootstrapController extends AppBootstrapController {
  @override
  AppBootstrapState build() => const AppBootstrapState.loading();
}

void main() {
  group('数据库路径与 Web 存储诊断', () {
    test('原生数据库使用 Application Support 解析目录且不硬编码开发者路径', () async {
      final support = await Directory.systemTemp.createTemp(
        'all-pets-support-',
      );
      addTearDown(() => support.delete(recursive: true));
      final service = IoDatabaseBackupService(
        applicationSupportDirectory: () async => support,
      );

      final path = await service.resolveNativeDatabasePath();

      expect(File(path).parent.path, support.path);
      expect(File(path).uri.pathSegments.last, appDatabaseFileName);
      expect(path, isNot(contains('/Documents/')));
    });

    test('诊断副本写入 Application Support 专用备份目录', () async {
      final support = await Directory.systemTemp.createTemp(
        'all-pets-support-',
      );
      addTearDown(() => support.delete(recursive: true));
      final service = IoDatabaseBackupService(
        applicationSupportDirectory: () async => support,
      );
      final database = File(await service.resolveNativeDatabasePath());
      await database.writeAsString('diagnostic fixture');

      final result = await service.createDiagnosticBackup();

      expect(result.supported, isTrue);
      expect(result.localPath, isNotNull);
      final backup = File(result.localPath!);
      expect(await backup.exists(), isTrue);
      expect(
        backup.parent.path,
        '${support.path}${Platform.pathSeparator}'
        '$databaseBackupDirectoryName',
      );
      expect(backup.path, isNot(contains('/Documents/')));
    });

    test('Web 数据库名称稳定且 inMemory 会进入明确失败状态', () async {
      expect(appDatabaseName, 'all_pets_journal');
      final diagnostics = WebDatabaseStorageDiagnostics()
        ..record(implementationName: 'inMemory');
      final database = _memoryDatabase();
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          webDatabaseStorageDiagnosticsProvider.overrideWithValue(diagnostics),
        ],
      );
      addTearDown(container.dispose);

      final state = await _waitForBootstrap(container);

      expect(state.status, AppBootstrapStatus.fatalError);
      expect(state.message, contains('临时内存数据库'));
    });
  });

  group('当前 schema 与 Mapper', () {
    test('全新创建当前 schema v4 且包含完整业务表', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();

      expect(database.schemaVersion, 4);
      final rows = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final names = rows.map((row) => row.read<String>('name')).toSet();
      expect(
        names,
        containsAll([
          'app_metadata',
          'media_assets',
          'pets',
          'user_preferences',
          'pet_records',
          'pet_record_media',
          'reminders',
          'care_tasks',
          'care_completions',
        ]),
      );
    });

    test('pets 关键索引存在且 operationId 唯一', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();

      final rows = await database
          .customSelect(
            "SELECT name, sql FROM sqlite_master WHERE type = 'index'",
          )
          .get();
      final byName = {
        for (final row in rows)
          row.read<String>('name'): row.readNullable<String>('sql'),
      };
      expect(byName, contains('pets_owner_active_idx'));
      expect(byName, contains('pets_operation_id_unique_idx'));
      expect(
        byName['pets_operation_id_unique_idx']?.toUpperCase(),
        contains('UNIQUE'),
      );
    });

    test('PetRowMapper 双向转换保留原始字段和版本化专属资料', () {
      const mapper = PetRowMapper();
      final source = _pet().copyWith(
        speciesDetails: const {'生活环境': '室内'},
        customBreedName: '自定义品系',
        legalStatus: 'ordinaryCompanion',
      );

      final row = mapper.toRow(source, operationId: 'mapper-operation');
      final restored = mapper.fromRow(row);

      expect(restored.id, source.id);
      expect(restored.weightValue, 4.8);
      expect(restored.weightUnit, WeightUnit.kg);
      expect(restored.speciesDetails, {'生活环境': '室内'});
      expect(row.speciesDetailsJson, contains('"schemaVersion":1'));
      expect(restored.operationId, 'mapper-operation');
    });

    test('未知 Pet enum 安全回退并记录诊断代码', () {
      final diagnostics = <PersistenceDiagnostic>[];
      final mapper = PetRowMapper(onDiagnostic: diagnostics.add);
      final row = const PetRowMapper()
          .toRow(_pet())
          .copyWith(
            species: 'future_species',
            sex: 'future_gender',
            managementMode: const Value('future_mode'),
            weightUnit: const Value('future_unit'),
          );

      final restored = mapper.fromRow(row);

      expect(restored.species, PetSpecies.other);
      expect(restored.gender, PetGender.unknown);
      expect(restored.managementUnit, PetManagementUnit.individual);
      expect(restored.weightUnit, isNull);
      expect(diagnostics, hasLength(4));
    });

    test('损坏或未来版本 speciesDetails 安全回退为空', () {
      final diagnostics = <PersistenceDiagnostic>[];
      final mapper = PetRowMapper(onDiagnostic: diagnostics.add);
      final base = const PetRowMapper().toRow(_pet());

      final invalid = mapper.fromRow(
        base.copyWith(speciesDetailsJson: const Value('{not-json')),
      );
      final future = mapper.fromRow(
        base.copyWith(
          speciesDetailsJson: const Value(
            '{"schemaVersion":99,"values":{"a":"b"}}',
          ),
        ),
      );

      expect(invalid.speciesDetails, isEmpty);
      expect(future.speciesDetails, isEmpty);
      expect(
        diagnostics.map((item) => item.code),
        containsAll([
          PersistenceDiagnosticCode.invalidSpeciesDetails,
          PersistenceDiagnosticCode.unsupportedSpeciesDetailsVersion,
        ]),
      );
    });

    test('UserPreferenceRowMapper 双向转换和未知值回退', () {
      final diagnostics = <PersistenceDiagnostic>[];
      final mapper = UserPreferenceRowMapper(onDiagnostic: diagnostics.add);
      final source = UserPreferences.defaults().copyWith(
        currentPetId: 'pet-persistence',
        weightUnitPreference: WeightUnitPreference.g,
        inAppRemindersEnabled: false,
      );
      final row = mapper.toRow(source);
      final restored = mapper.fromRow(row);
      final unknown = mapper.fromRow(
        row.copyWith(weightUnitPreference: 'future_preference'),
      );

      expect(restored.weightUnitPreference, WeightUnitPreference.g);
      expect(restored.inAppRemindersEnabled, isFalse);
      expect(unknown.weightUnitPreference, WeightUnitPreference.byPet);
      expect(
        diagnostics.single.code,
        PersistenceDiagnosticCode.unknownWeightUnitPreference,
      );
    });

    test('集中迁移函数支持 v1 框架并拒绝降级', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      final migrator = database.createMigrator();

      await runAppDatabaseMigration(
        database: database,
        migrator: migrator,
        from: 1,
        to: 1,
      );
      expect(
        () => runAppDatabaseMigration(
          database: database,
          migrator: migrator,
          from: 2,
          to: 1,
        ),
        throwsStateError,
      );
    });
  });

  group('宠物与偏好持久化', () {
    test('创建宠物后关闭并重新打开文件数据库仍存在', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/persistence.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      var repository = DriftPetRepository(database, const PetRowMapper());
      await repository.createPet(operationId: 'create-once', pet: _pet());
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      repository = DriftPetRepository(database, const PetRowMapper());
      final restored = await repository.getPetById('pet-persistence');

      expect(restored?.name, '本地伙伴');
      expect(restored?.weightUnit, WeightUnit.kg);
    });

    test('编辑宠物后重新打开仍保留修改且只更新同一 id', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/edit.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      var repository = DriftPetRepository(database, const PetRowMapper());
      await repository.createPet(operationId: 'create-edit', pet: _pet());
      await repository.updatePet(
        operationId: 'update-edit',
        pet: _pet(name: '修改后伙伴', updatedAt: DateTime(2026, 7, 28)),
      );
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      repository = DriftPetRepository(database, const PetRowMapper());
      final pets = await repository.getAllPets();

      expect(pets, hasLength(1));
      expect(pets.single.id, 'pet-persistence');
      expect(pets.single.name, '修改后伙伴');
    });

    test('软删除后有效查询和数量正确', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final repository = DriftPetRepository(database, const PetRowMapper());
      await repository.createPet(operationId: 'create-delete', pet: _pet());

      await repository.deletePet(
        operationId: 'delete-once',
        id: 'pet-persistence',
      );

      expect(await repository.getPetById('pet-persistence'), isNull);
      expect(await repository.getAllPets(), isEmpty);
      expect(await repository.countPets(), 0);
    });

    test('重复 operationId 创建只写入一条', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final repository = DriftPetRepository(database, const PetRowMapper());

      final first = await repository.createPet(
        operationId: 'same-operation',
        pet: _pet(),
      );
      final second = await repository.createPet(
        operationId: 'same-operation',
        pet: _pet(id: 'pet-second', name: '不应新增'),
      );

      expect(second.id, first.id);
      expect(await repository.countPets(), 1);
    });

    test('currentPetId 和三个偏好关闭重开后保留', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/preferences.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      final pets = DriftPetRepository(database, const PetRowMapper());
      var preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(operationId: 'preference-pet', pet: _pet());
      await preferences.updateCurrentPetId('pet-persistence');
      await preferences.updateWeightUnitPreference(WeightUnitPreference.g);
      await preferences.updateInAppReminders(false);
      await preferences.updateGentleMotion(false);
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      final restored = await preferences.getPreferences();

      expect(restored.currentPetId, 'pet-persistence');
      expect(restored.weightUnitPreference, WeightUnitPreference.g);
      expect(restored.inAppRemindersEnabled, isFalse);
      expect(restored.gentleMotionEnabled, isFalse);
    });

    test('宠物、偏好、提醒、照护完成和带媒体记录关闭重开后恢复', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/full-graph.sqlite');
      final storage = IoMediaStorageService(
        applicationSupportDirectory: () async => directory,
      );
      final now = DateTime(2026, 8, 22, 9, 30);

      var database = AppDatabase(NativeDatabase(file));
      await database.verifyOpen();
      var pets = DriftPetRepository(database, const PetRowMapper());
      var preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      var reminders = DriftReminderRepository(
        database,
        const ReminderRowMapper(),
      );
      var tasks = DriftCareTaskRepository(database, const CareTaskRowMapper());
      var completions = DriftCareCompletionRepository(
        database,
        const CareCompletionRowMapper(),
      );
      var recordMedia = DriftRecordMediaRepository(database);
      final recordService = RecordMediaService(
        database: database,
        recordRepository: DriftRecordRepository(
          database,
          const PetRecordRowMapper(),
        ),
        recordMediaRepository: recordMedia,
        mediaAssetRepository: DriftMediaAssetRepository(database),
        mediaStorage: storage,
        createMediaId: () => 'media-full-graph',
        clock: () => now,
      );

      await pets.createPet(
        operationId: 'full-graph-pet',
        pet: _pet(id: 'pet-full-graph', name: '重开伙伴'),
      );
      await preferences.updateCurrentPetId('pet-full-graph');
      await preferences.updateWeightUnitPreference(WeightUnitPreference.g);
      await preferences.updateInAppReminders(false);
      await reminders.create(
        PetReminder(
          id: 'reminder-full-graph',
          petId: 'pet-full-graph',
          reminderType: ReminderType.feeding,
          title: '晚间喂食',
          scheduledAt: now.add(const Duration(hours: 2)),
          repeatRule: const CareRepeatRule.daily(),
          isImportant: true,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await tasks.create(
        CareTask(
          id: 'task-full-graph',
          petId: 'pet-full-graph',
          title: '晚间喂食',
          taskType: CareTaskType.feeding,
          scheduledAt: now.add(const Duration(hours: 2)),
          dueAt: now.add(const Duration(hours: 3)),
          repeatRule: const CareRepeatRule.daily(),
          status: CareTaskStatus.completed,
          priority: CareTaskPriority.high,
          sourceReminderId: 'reminder-full-graph',
          generatedRecordType: PetRecordType.feeding,
          createdAt: now,
          updatedAt: now,
          resolvedByLocalActorId: 'local-test-actor',
          resolvedAt: now.add(const Duration(hours: 2, minutes: 10)),
        ),
      );
      await recordService.createRecord(
        record: PetRecord(
          id: 'record-full-graph',
          petId: 'pet-full-graph',
          type: PetRecordType.feeding,
          title: '吃完晚餐',
          content: '恢复后仍可见',
          occurredAt: now.add(const Duration(hours: 2, minutes: 10)),
        ),
        photos: [
          PendingPetPhoto(
            bytes: Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 0x01]),
            originalFileName: 'full-graph.png',
            mimeType: 'image/png',
            width: 1,
            height: 1,
          ),
        ],
      );
      await database
          .into(database.careCompletions)
          .insert(
            const CareCompletionRowMapper().toCompanion(
              CareCompletion(
                id: 'completion-full-graph',
                taskId: 'task-full-graph',
                petId: 'pet-full-graph',
                completedByLocalActorId: 'local-test-actor',
                completedAt: now.add(const Duration(hours: 2, minutes: 10)),
                note: '完成后补记',
                linkedRecordId: 'record-full-graph',
                idempotencyKey: 'completion-full-graph-key',
                createdAt: now.add(const Duration(hours: 2, minutes: 10)),
              ),
            ),
          );
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      await database.verifyOpen();
      pets = DriftPetRepository(database, const PetRowMapper());
      preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      reminders = DriftReminderRepository(database, const ReminderRowMapper());
      tasks = DriftCareTaskRepository(database, const CareTaskRowMapper());
      completions = DriftCareCompletionRepository(
        database,
        const CareCompletionRowMapper(),
      );
      final records = DriftRecordRepository(
        database,
        const PetRecordRowMapper(),
      );
      recordMedia = DriftRecordMediaRepository(database);

      expect((await pets.getPetById('pet-full-graph'))?.name, '重开伙伴');
      final restoredPreferences = await preferences.getPreferences();
      expect(restoredPreferences.currentPetId, 'pet-full-graph');
      expect(restoredPreferences.weightUnitPreference, WeightUnitPreference.g);
      expect(restoredPreferences.inAppRemindersEnabled, isFalse);

      final restoredReminder = await reminders.getById('reminder-full-graph');
      expect(restoredReminder?.title, '晚间喂食');
      expect(restoredReminder?.repeatRule.frequency, CareRepeatFrequency.daily);
      expect(restoredReminder?.isImportant, isTrue);

      final restoredTask = await tasks.fetchById('task-full-graph');
      expect(restoredTask?.status, CareTaskStatus.completed);
      expect(restoredTask?.sourceReminderId, 'reminder-full-graph');
      expect(restoredTask?.generatedRecordType, PetRecordType.feeding);

      final restoredRecord = await records.fetchById('record-full-graph');
      expect(restoredRecord?.title, '吃完晚餐');
      expect(restoredRecord?.content, '恢复后仍可见');
      final restoredMedia = await recordMedia.listForRecord(
        'record-full-graph',
      );
      expect(restoredMedia, hasLength(1));
      expect(
        restoredMedia.single.asset.localStorageKey,
        'pet_media/media-full-graph.png',
      );
      expect(await storage.read(restoredMedia.single.asset.localStorageKey), [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x01,
      ]);

      final restoredCompletion = await completions.byTask('task-full-graph');
      expect(restoredCompletion?.linkedRecordId, 'record-full-graph');
      expect(restoredCompletion?.note, '完成后补记');
    });

    test('无效 currentPetId 在 Bootstrap 时修复为第一只有效宠物', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final pets = DriftPetRepository(database, const PetRowMapper());
      final preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(operationId: 'repair-pet', pet: _pet());
      await preferences.getPreferences();
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await database.customStatement(
        "UPDATE user_preferences SET current_pet_id = 'missing-pet'",
      );

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);
      final state = await _waitForBootstrap(container);

      expect(state.status, AppBootstrapStatus.ready);
      expect(
        (await preferences.getPreferences()).currentPetId,
        'pet-persistence',
      );
    });

    test('冷启动按宠物数量和当前选择恢复正确入口', () async {
      final emptyDatabase = _memoryDatabase();
      final emptyContainer = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(emptyDatabase)],
      );
      expect(
        (await _waitForBootstrap(emptyContainer)).status,
        AppBootstrapStatus.empty,
      );
      expect(
        await DriftPetRepository(
          emptyDatabase,
          const PetRowMapper(),
        ).countPets(),
        0,
      );
      emptyContainer.dispose();
      await emptyDatabase.close();

      final onePetDatabase = _memoryDatabase();
      final onePetRepository = DriftPetRepository(
        onePetDatabase,
        const PetRowMapper(),
      );
      final onePetPreferences = DriftUserPreferenceRepository(
        onePetDatabase,
        const UserPreferenceRowMapper(),
      );
      await onePetRepository.createPet(
        operationId: 'one-pet-no-current',
        pet: _pet(id: 'pet-one', name: '第一只'),
      );
      final onePetContainer = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(onePetDatabase)],
      );
      expect(
        (await _waitForBootstrap(onePetContainer)).status,
        AppBootstrapStatus.ready,
      );
      expect(
        (await onePetPreferences.getPreferences()).currentPetId,
        'pet-one',
      );
      onePetContainer.dispose();
      await onePetDatabase.close();

      final validSelectionDatabase = _memoryDatabase();
      final validSelectionPets = DriftPetRepository(
        validSelectionDatabase,
        const PetRowMapper(),
      );
      final validSelectionPreferences = DriftUserPreferenceRepository(
        validSelectionDatabase,
        const UserPreferenceRowMapper(),
      );
      await validSelectionPets.createPet(
        operationId: 'valid-first',
        pet: _pet(id: 'pet-first', name: '第一只'),
      );
      await validSelectionPets.createPet(
        operationId: 'valid-second',
        pet: _pet(
          id: 'pet-second',
          name: '第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await validSelectionPreferences.updateCurrentPetId('pet-second');
      final validSelectionContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(validSelectionDatabase),
        ],
      );
      expect(
        (await _waitForBootstrap(validSelectionContainer)).status,
        AppBootstrapStatus.ready,
      );
      expect(
        (await validSelectionPreferences.getPreferences()).currentPetId,
        'pet-second',
      );
      validSelectionContainer.dispose();
      await validSelectionDatabase.close();

      final staleSelectionDatabase = _memoryDatabase();
      final staleSelectionPets = DriftPetRepository(
        staleSelectionDatabase,
        const PetRowMapper(),
      );
      final staleSelectionPreferences = DriftUserPreferenceRepository(
        staleSelectionDatabase,
        const UserPreferenceRowMapper(),
      );
      await staleSelectionPets.createPet(
        operationId: 'stale-first',
        pet: _pet(id: 'pet-stale-first', name: '修复后的第一只'),
      );
      await staleSelectionPets.createPet(
        operationId: 'stale-second',
        pet: _pet(
          id: 'pet-stale-second',
          name: '第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await staleSelectionPreferences.getPreferences();
      await staleSelectionDatabase.customStatement('PRAGMA foreign_keys = OFF');
      await staleSelectionDatabase.customStatement(
        "UPDATE user_preferences SET current_pet_id = 'missing-pet'",
      );
      final staleSelectionContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(staleSelectionDatabase),
        ],
      );
      expect(
        (await _waitForBootstrap(staleSelectionContainer)).status,
        AppBootstrapStatus.ready,
      );
      expect(
        (await staleSelectionPreferences.getPreferences()).currentPetId,
        'pet-stale-first',
      );
      staleSelectionContainer.dispose();
      await staleSelectionDatabase.close();

      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/restore-selection.sqlite');
      var reopenDatabase = AppDatabase(NativeDatabase(file));
      var reopenPets = DriftPetRepository(reopenDatabase, const PetRowMapper());
      var reopenPreferences = DriftUserPreferenceRepository(
        reopenDatabase,
        const UserPreferenceRowMapper(),
      );
      await reopenPets.createPet(
        operationId: 'reopen-first',
        pet: _pet(id: 'pet-reopen-first', name: '第一只'),
      );
      await reopenPets.createPet(
        operationId: 'reopen-second',
        pet: _pet(
          id: 'pet-reopen-second',
          name: '第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await reopenPreferences.updateCurrentPetId('pet-reopen-second');
      await reopenDatabase.close();

      reopenDatabase = AppDatabase(NativeDatabase(file));
      reopenPets = DriftPetRepository(reopenDatabase, const PetRowMapper());
      reopenPreferences = DriftUserPreferenceRepository(
        reopenDatabase,
        const UserPreferenceRowMapper(),
      );
      final reopenContainer = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(reopenDatabase)],
      );
      expect(
        (await _waitForBootstrap(reopenContainer)).status,
        AppBootstrapStatus.ready,
      );
      expect(await reopenPets.countPets(), 2);
      expect(
        (await reopenPreferences.getPreferences()).currentPetId,
        'pet-reopen-second',
      );
      reopenContainer.dispose();
      await reopenDatabase.close();
    });

    test('文件数据库重开后失效当前宠物选择确定性修复且保留真实宠物', () async {
      final directory = await Directory.systemTemp.createTemp(
        'all-pets-stale-current-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/stale-current.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      final initialPets = DriftPetRepository(database, const PetRowMapper());
      final initialPreferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await initialPets.createPet(
        operationId: 'stale-reopen-first',
        pet: _pet(id: 'pet-stale-reopen-first', name: '重开后首只'),
      );
      await initialPets.createPet(
        operationId: 'stale-reopen-second',
        pet: _pet(
          id: 'pet-stale-reopen-second',
          name: '重开后第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await initialPreferences.getPreferences();
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await database.customStatement(
        "UPDATE user_preferences SET current_pet_id = 'missing-after-restart'",
      );
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      final reopenedContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          mediaStorageServiceProvider.overrideWithValue(
            const UnsupportedMediaStorageService(),
          ),
        ],
      );
      addTearDown(reopenedContainer.dispose);

      final state = await _waitForBootstrap(reopenedContainer);
      expect(state.status, AppBootstrapStatus.ready);

      final reopenedPets = DriftPetRepository(database, const PetRowMapper());
      final repairedPreferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      final restoredPets = await reopenedPets.getAllPets();
      expect(
        restoredPets.map((pet) => pet.id),
        containsAll(['pet-stale-reopen-first', 'pet-stale-reopen-second']),
      );
      expect(restoredPets, hasLength(2));
      expect(
        (await repairedPreferences.getPreferences()).currentPetId,
        'pet-stale-reopen-first',
      );
    });

    testWidgets('取消首次建档后仍保持空工作区', (tester) async {
      final database = _memoryDatabase();
      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('first-launch-page')), findsOneWidget);
      await tester.tap(find.byKey(const Key('add-first-pet-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pet-species-page')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('first-launch-page')), findsOneWidget);
      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        0,
      );
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('就绪工作区返回宠物页面后保持首页且不进入启动页', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      final preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(
        operationId: 'route-first',
        pet: _pet(id: 'pet-route-first', name: '第一只'),
      );
      await pets.createPet(
        operationId: 'route-second',
        pet: _pet(
          id: 'pet-route-second',
          name: '第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await preferences.updateCurrentPetId('pet-route-second');
      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.text('第二只'), findsWidgets);
      await tester.tap(find.byKey(const Key('open-all-pets')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('all-pets-page')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.byKey(const Key('splash-page')), findsNothing);
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('空数据库冷启动显示首启页', (tester) async {
      final database = _memoryDatabase();
      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('first-launch-page')), findsOneWidget);
      expect(find.byKey(const Key('home-page')), findsNothing);
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('单只宠物无当前选择时修复并显示首页身份', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      final preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(
        operationId: 'one-pet-home',
        pet: _pet(id: 'pet-one-home', name: '唯一伙伴'),
      );

      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.text('唯一伙伴'), findsWidgets);
      expect((await preferences.getPreferences()).currentPetId, 'pet-one-home');
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('有效当前选择冷启动显示对应首页身份', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      final preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(
        operationId: 'valid-home-first',
        pet: _pet(id: 'pet-valid-first', name: '第一只'),
      );
      await pets.createPet(
        operationId: 'valid-home-second',
        pet: _pet(
          id: 'pet-valid-second',
          name: '被保留的选择',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await preferences.updateCurrentPetId('pet-valid-second');

      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.text('被保留的选择'), findsWidgets);
      expect(
        (await preferences.getPreferences()).currentPetId,
        'pet-valid-second',
      );
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('过期当前选择冷启动修复并显示首只宠物身份', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      final preferences = DriftUserPreferenceRepository(
        database,
        const UserPreferenceRowMapper(),
      );
      await pets.createPet(
        operationId: 'stale-home-first',
        pet: _pet(id: 'pet-stale-home-first', name: '修复目标'),
      );
      await pets.createPet(
        operationId: 'stale-home-second',
        pet: _pet(
          id: 'pet-stale-home-second',
          name: '第二只',
          updatedAt: DateTime(2026, 7, 28),
        ),
      );
      await preferences.getPreferences();
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await database.customStatement(
        "UPDATE user_preferences SET current_pet_id = 'missing-pet'",
      );

      await _pumpWithDatabase(tester, database, initialLocation: '/home');

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.text('修复目标'), findsWidgets);
      expect(
        (await preferences.getPreferences()).currentPetId,
        'pet-stale-home-first',
      );
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('通过宠物选择控制器写入后重开仍显示相同首页身份', (tester) async {
      late AppDatabase database;
      await tester.runAsync(() async {
        final directory = await Directory.systemTemp.createTemp('all-pets-db-');
        addTearDown(() => directory.delete(recursive: true));
        final file = File('${directory.path}/selection-reopen.sqlite');
        database = AppDatabase(NativeDatabase(file));
        final pets = DriftPetRepository(database, const PetRowMapper());
        final preferences = DriftUserPreferenceRepository(
          database,
          const UserPreferenceRowMapper(),
        );
        await pets.createPet(
          operationId: 'ui-reopen-first',
          pet: _pet(id: 'pet-ui-reopen-first', name: '第一只'),
        );
        await pets.createPet(
          operationId: 'ui-reopen-second',
          pet: _pet(
            id: 'pet-ui-reopen-second',
            name: '重开后仍选中',
            updatedAt: DateTime(2026, 7, 28),
          ),
        );
        final selectionContainer = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(database)],
        );
        await selectionContainer
            .read(petMutationProvider.notifier)
            .selectPet('pet-ui-reopen-second');
        expect(
          (await preferences.getPreferences()).currentPetId,
          'pet-ui-reopen-second',
        );
        selectionContainer.dispose();
        await database.close();
        database = AppDatabase(NativeDatabase(file));
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            mediaStorageServiceProvider.overrideWithValue(
              const UnsupportedMediaStorageService(),
            ),
          ],
          child: const AllPetsJournalApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-page')), findsOneWidget);
      expect(find.byKey(const Key('splash-page')), findsNothing);
      expect(find.text('重开后仍选中'), findsWidgets);
      await _disposeDatabaseApp(tester, database);
    });
  });

  group('首次启动、示例与清除', () {
    test('空数据库不自动导入示例', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      final pets = DriftPetRepository(database, const PetRowMapper());
      final metadata = AppMetadataRepository(database);

      expect(await pets.countPets(), 0);
      expect(await metadata.getBool(metadataExampleDataImported), isFalse);
    });

    test('主动加载示例只导入一次并设置当前宠物', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final service = ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      );

      expect(await service.importExamples(), isTrue);
      expect(await service.importExamples(), isFalse);
      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        6,
      );
      expect(
        (await DriftUserPreferenceRepository(
          database,
          const UserPreferenceRowMapper(),
        ).getPreferences()).currentPetId,
        mockPets.first.id,
      );
    });

    test('示例导入中途失败时事务完整回滚', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final service = ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      );

      await expectLater(
        service.importExamples(
          beforeInsert: (index, _) {
            if (index == 2) {
              throw StateError('synthetic-import-failure');
            }
          },
        ),
        throwsStateError,
      );

      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        0,
      );
      expect(
        await AppMetadataRepository(
          database,
        ).getBool(metadataExampleDataImported),
        isFalse,
      );
    });

    test('已有第一只宠物时不会自动或主动混入示例', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      final pets = DriftPetRepository(database, const PetRowMapper());
      await pets.createPet(operationId: 'real-first-pet', pet: _pet());
      final imported = await ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      ).importExamples();

      expect(imported, isFalse);
      expect(await pets.countPets(), 1);
    });

    test('事务清除只删除 C1.1 数据且不会恢复示例', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      ).importExamples();

      await DatabaseResetService(database).clearC11Data();

      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        0,
      );
      expect(
        await AppMetadataRepository(
          database,
        ).getBool(metadataExampleDataImported),
        isFalse,
      );
    });

    test('清除本地数据后关闭重开数据库仍为空', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/clear-reopen.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      await ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      ).importExamples();
      await DatabaseResetService(database).clearC11Data();
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        0,
      );
      expect(
        await AppMetadataRepository(
          database,
        ).getBool(metadataExampleDataImported),
        isFalse,
      );
    });

    test('示例导入关闭重开后保持六只且重复导入不增加', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/examples-reopen.sqlite');

      var database = AppDatabase(NativeDatabase(file));
      var service = ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      );
      expect(await service.importExamples(), isTrue);
      expect(await service.importExamples(), isFalse);
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      service = ExampleDataImportService(
        database,
        const PetRowMapper(),
        const UserPreferenceRowMapper(),
      );
      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        6,
      );
      expect(await service.importExamples(), isFalse);
      expect(
        await DriftPetRepository(database, const PetRowMapper()).countPets(),
        6,
      );
    });

    testWidgets('空数据库进入可操作首启页且 320px 无溢出', (tester) async {
      final database = _memoryDatabase();
      await _pumpWithDatabase(
        tester,
        database,
        initialLocation: '/home',
        size: const Size(320, 700),
      );

      expect(find.byKey(const Key('first-launch-page')), findsOneWidget);
      expect(find.byKey(const Key('add-first-pet-button')), findsOneWidget);
      expect(find.byKey(const Key('load-example-pets-button')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('清除确认取消不会改变宠物数据', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      await pets.createPet(operationId: 'cancel-clear-pet', pet: _pet());
      await _pumpWithDatabase(tester, database);

      final clearButton = find.byKey(const Key('clear-local-data-button'));
      await tester.ensureVisible(clearButton);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('取消').last);
      await tester.pumpAndSettle();

      expect(await pets.countPets(), 1);
      expect(find.byKey(const Key('profile-page')), findsOneWidget);
      await _disposeDatabaseApp(tester, database);
    });

    testWidgets('确认清除后进入空状态且不自动导入示例', (tester) async {
      final database = _memoryDatabase();
      final pets = DriftPetRepository(database, const PetRowMapper());
      await pets.createPet(operationId: 'confirm-clear-pet', pet: _pet());
      await _pumpWithDatabase(tester, database);

      final clearButton = find.byKey(const Key('clear-local-data-button'));
      await tester.ensureVisible(clearButton);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('destructive-confirm-continue')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('destructive-confirm-field')),
        '本人确定清除本地数据',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('destructive-confirm-submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('first-launch-page')), findsOneWidget);
      expect(await pets.countPets(), 0);
      await _disposeDatabaseApp(tester, database);
    });
  });

  group('Bootstrap 与恢复', () {
    testWidgets('启动 loading 状态有明确页面', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appBootstrapProvider.overrideWith(_LoadingBootstrapController.new),
          ],
          child: const AllPetsJournalApp(initialLocation: '/home'),
        ),
      );
      await tester.pump();

      expect(find.text('正在读取本地档案…'), findsOneWidget);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.routerConfig, isNotNull);
      expect(tester.takeException(), isNull);
    });

    test('Bootstrap 空库进入 empty，有宠物进入 ready', () async {
      final emptyDatabase = _memoryDatabase();
      final emptyContainer = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(emptyDatabase)],
      );
      expect(
        (await _waitForBootstrap(emptyContainer)).status,
        AppBootstrapStatus.empty,
      );
      emptyContainer.dispose();
      await emptyDatabase.close();

      final readyDatabase = _memoryDatabase();
      addTearDown(readyDatabase.close);
      await DriftPetRepository(
        readyDatabase,
        const PetRowMapper(),
      ).createPet(operationId: 'bootstrap-ready', pet: _pet());
      final readyContainer = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(readyDatabase)],
      );
      addTearDown(readyContainer.dispose);
      expect(
        (await _waitForBootstrap(readyContainer)).status,
        AppBootstrapStatus.ready,
      );
    });

    test('数据库打开失败进入 recoveryRequired 且不自动删除', () async {
      final database = _FailingOpenDatabase();
      final backup = _CountingBackupService();
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          databaseBackupServiceProvider.overrideWithValue(backup),
        ],
      );
      addTearDown(container.dispose);

      final state = await _waitForBootstrap(container);

      expect(state.status, AppBootstrapStatus.recoveryRequired);
      expect(backup.backupCalls, 0);
      expect(backup.deleteCalls, 0);
    });

    test('重试只重新打开，成功后进入 empty 且不删除数据', () async {
      final failing = _FailingOpenDatabase();
      final healthy = _memoryDatabase();
      final backup = _CountingBackupService();
      var builds = 0;
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            builds += 1;
            return builds == 1 ? failing : healthy;
          }),
          databaseBackupServiceProvider.overrideWithValue(backup),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(failing.close);
      addTearDown(healthy.close);
      expect(
        (await _waitForBootstrap(container)).status,
        AppBootstrapStatus.recoveryRequired,
      );

      await container.read(appBootstrapProvider.notifier).retry();
      final state = await _waitForBootstrap(container);

      expect(state.status, AppBootstrapStatus.empty);
      expect(backup.deleteCalls, 0);
    });

    test('诊断重建每次只由用户动作触发一次', () async {
      final failing = _FailingOpenDatabase();
      final healthy = _memoryDatabase();
      final backup = _CountingBackupService();
      var builds = 0;
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            builds += 1;
            return builds == 1 ? failing : healthy;
          }),
          databaseBackupServiceProvider.overrideWithValue(backup),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(failing.close);
      addTearDown(healthy.close);
      await _waitForBootstrap(container);

      await container
          .read(appBootstrapProvider.notifier)
          .preserveDiagnosticAndRebuild();

      expect(backup.backupCalls, 1);
      expect(backup.deleteCalls, 1);
      expect(container.read(appBootstrapProvider).recoveryAttempts, 1);
      expect(
        container.read(appBootstrapProvider).status,
        AppBootstrapStatus.empty,
      );
    });
  });
}
