import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/bootstrap/example_data_import_service.dart';
import 'package:all_pets_journal/core/persistence/database_constants.dart';
import 'package:all_pets_journal/core/persistence/database_reset_service.dart';
import 'package:all_pets_journal/core/persistence/id_generator.dart';
import 'package:all_pets_journal/core/persistence/local_actor_identity_service.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_completion_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_task_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/d2_time.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/reminder_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/user_preference_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/core/persistence/repositories/app_metadata_repository.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/care/data/drift_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/drift_care_task_repository.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/care/services/care_schedule_service.dart';
import 'package:all_pets_journal/features/care/services/care_task_action_service.dart';
import 'package:all_pets_journal/features/pets/services/pet_lifecycle_service.dart';
import 'package:all_pets_journal/features/records/data/drift_record_repository.dart';
import 'package:all_pets_journal/features/reminders/data/drift_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/services/reminder_scheduling_service.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:all_pets_journal/models/user_preferences.dart';
import 'package:all_pets_journal/models/weight_unit.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _petMapper = PetRowMapper();
const _recordMapper = PetRecordRowMapper();
const _reminderMapper = ReminderRowMapper();
const _taskMapper = CareTaskRowMapper();
const _completionMapper = CareCompletionRowMapper();
const _preferenceMapper = UserPreferenceRowMapper();
final _baseTime = DateTime(2025, 1, 31, 8, 30, 15, 987, 654);

AppDatabase _memoryDatabase() => AppDatabase(NativeDatabase.memory());

Pet _pet(String id, {DateTime? deletedAt}) => mockPets.first.copyWith(
  id: id,
  name: '本地测试宠物',
  operationId: 'op-$id',
  createdAt: _baseTime,
  updatedAt: _baseTime,
  deletedAt: deletedAt,
);

Future<void> _insertPet(AppDatabase database, String id) => database
    .into(database.pets)
    .insert(_petMapper.toCompanion(_pet(id), operationId: 'op-$id'));

CareTask _task({
  String id = 'task-1',
  String petId = 'pet-1',
  String? sourceReminderId,
  CareRepeatRule repeatRule = const CareRepeatRule.once(),
  PetRecordType? generatedRecordType = PetRecordType.feeding,
  CareTaskStatus status = CareTaskStatus.pending,
  DateTime? scheduledAt,
  DateTime? resolvedAt,
  String? resolvedBy,
}) {
  final scheduled = scheduledAt ?? _baseTime;
  return CareTask(
    id: id,
    petId: petId,
    title: '早餐',
    taskType: CareTaskType.feeding,
    scheduledAt: scheduled,
    dueAt: scheduled.add(const Duration(hours: 1)),
    repeatRule: repeatRule,
    status: status,
    priority: CareTaskPriority.normal,
    sourceReminderId: sourceReminderId,
    generatedRecordType: generatedRecordType,
    createdAt: _baseTime,
    updatedAt: resolvedAt ?? _baseTime,
    resolvedAt: resolvedAt,
    resolvedByLocalActorId: resolvedBy,
  );
}

PetReminder _reminder({
  String id = 'reminder-1',
  String petId = 'pet-1',
  DateTime? scheduledAt,
  CareRepeatRule repeatRule = const CareRepeatRule.daily(),
  bool enabled = true,
}) => PetReminder(
  id: id,
  petId: petId,
  reminderType: ReminderType.feeding,
  title: '早餐提醒',
  scheduledAt: scheduledAt ?? _baseTime,
  repeatRule: repeatRule,
  isEnabled: enabled,
  createdAt: _baseTime,
  updatedAt: _baseTime,
);

CareTaskActionService _actionService(
  AppDatabase database, {
  CareTaskActionHook? beforeStage,
}) => CareTaskActionService(
  database: database,
  actor: LocalActorIdentityService(
    AppMetadataRepository(database),
    random: Random(7),
  ),
  ids: IdGenerator(random: Random(11), clock: () => _baseTime),
  schedule: const CareScheduleService(),
  taskMapper: _taskMapper,
  completionMapper: _completionMapper,
  recordMapper: _recordMapper,
  reminderMapper: _reminderMapper,
  beforeStage: beforeStage,
);

class _V1FixtureDatabase extends AppDatabase {
  _V1FixtureDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(appMetadataEntries);
      await migrator.createTable(mediaAssets);
      await migrator.createTable(pets);
      await migrator.createTable(userPreferenceEntries);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

Future<int> _count(AppDatabase database, String table) async =>
    (await database
            .customSelect('SELECT COUNT(*) AS value FROM $table')
            .getSingle())
        .read<int>('value');

void main() {
  group('D2 schema v2', () {
    test('新库包含四张 D2 表、外键和必要索引', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();

      final tables =
          (await database
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type='table'",
                  )
                  .get())
              .map((row) => row.read<String>('name'));
      expect(
        tables,
        containsAll([
          'pet_records',
          'reminders',
          'care_tasks',
          'care_completions',
        ]),
      );
      expect(
        (await database.customSelect('PRAGMA foreign_keys').getSingle())
            .read<int>('foreign_keys'),
        1,
      );
      final indexes =
          (await database
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type='index'",
                  )
                  .get())
              .map((row) => row.read<String>('name'));
      expect(
        indexes,
        containsAll([
          'care_tasks_reminder_occurrence_unique_idx',
          'care_completions_task_unique_idx',
          'care_completions_idempotency_unique_idx',
          'care_completions_linked_record_unique_idx',
        ]),
      );
    });

    test('复合外键阻止跨宠物关联', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await _insertPet(database, 'pet-2');
      await database
          .into(database.reminders)
          .insert(_reminderMapper.toCompanion(_reminder()));

      await expectLater(
        database
            .into(database.careTasks)
            .insert(
              _taskMapper.toCompanion(
                _task(
                  petId: 'pet-2',
                  sourceReminderId: 'reminder-1',
                  repeatRule: const CareRepeatRule.daily(),
                ),
              ),
            ),
        throwsA(anything),
      );
    });

    test('任务 occurrence 唯一，standalone NULL source 可并存', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await database
          .into(database.reminders)
          .insert(_reminderMapper.toCompanion(_reminder()));
      await database
          .into(database.careTasks)
          .insert(
            _taskMapper.toCompanion(
              _task(
                id: 'source-1',
                sourceReminderId: 'reminder-1',
                repeatRule: const CareRepeatRule.daily(),
              ),
            ),
          );
      await expectLater(
        database
            .into(database.careTasks)
            .insert(
              _taskMapper.toCompanion(
                _task(
                  id: 'source-2',
                  sourceReminderId: 'reminder-1',
                  repeatRule: const CareRepeatRule.daily(),
                ),
              ),
            ),
        throwsA(anything),
      );
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task(id: 'standalone-1')));
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task(id: 'standalone-2')));
      expect(await _count(database, 'care_tasks'), 3);
    });
  });

  test('真实 v1 文件迁移到当前 schema v4 且保留原数据', () async {
    final directory = await Directory.systemTemp.createTemp('all-pets-v1-v4-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/migration.sqlite');
    final v1 = _V1FixtureDatabase(NativeDatabase(file));
    await v1.verifyOpen();
    final activePet = _pet('pet-active');
    final deletedPet = _pet('pet-deleted', deletedAt: _baseTime);
    await v1
        .into(v1.pets)
        .insert(_petMapper.toCompanion(activePet, operationId: 'op-active'));
    await v1
        .into(v1.pets)
        .insert(_petMapper.toCompanion(deletedPet, operationId: 'op-deleted'));
    await v1
        .into(v1.userPreferenceEntries)
        .insert(
          _preferenceMapper.toCompanion(
            UserPreferences.defaults(now: _baseTime).copyWith(
              currentPetId: activePet.id,
              weightUnitPreference: WeightUnitPreference.g,
            ),
          ),
        );
    await v1
        .into(v1.appMetadataEntries)
        .insert(
          AppMetadataEntriesCompanion.insert(
            key: metadataLocalActorId,
            value: '11111111-1111-4111-8111-111111111111',
            updatedAt: _baseTime.toUtc(),
          ),
        );
    await v1.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    await migrated.verifyOpen();
    expect(migrated.schemaVersion, 4);
    expect(
      (await migrated.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      4,
    );
    expect(await _count(migrated, 'pets'), 2);
    expect(
      (await migrated.select(migrated.pets).get()).where(
        (row) => row.deletedAt != null,
      ),
      hasLength(1),
    );
    final preferences = await migrated
        .select(migrated.userPreferenceEntries)
        .getSingle();
    expect(preferences.currentPetId, activePet.id);
    expect(preferences.weightUnitPreference, 'g');
    expect(
      await AppMetadataRepository(migrated).getValue(metadataLocalActorId),
      '11111111-1111-4111-8111-111111111111',
    );
    for (final table in [
      'pet_records',
      'reminders',
      'care_tasks',
      'care_completions',
    ]) {
      expect(await _count(migrated, table), 0);
    }
    expect(await _count(migrated, 'pet_record_media'), 0);
  });

  group('local actor and recurrence', () {
    test('localActorId 是稳定 UUID v4，清除后重新生成', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      final service = LocalActorIdentityService(
        AppMetadataRepository(database),
        random: Random(13),
      );
      final first = await service.getOrCreate();
      expect(first, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(first.split('-')[2].startsWith('4'), isTrue);
      expect(await service.getOrCreate(), first);
      await DatabaseResetService(database).clearC11Data();
      final second = await service.getOrCreate();
      expect(second, isNot(first));
    });

    test('时间归一到 UTC 秒精度', () {
      final normalized = normalizeToSecond(_baseTime);
      expect(normalized.isUtc, isTrue);
      expect(normalized.millisecond, 0);
      expect(normalized.microsecond, 0);
    });

    test('日、N 日和每周重复保持本地墙上时间', () {
      const schedule = CareScheduleService();
      final daily = schedule.createNextTask(
        _task(repeatRule: const CareRepeatRule.daily()),
        resolvedAt: DateTime(2025, 1, 31, 9),
      )!;
      expect(daily.scheduledAt, DateTime(2025, 2, 1, 8, 30, 15));
      final everyThree = schedule.createNextTask(
        _task(repeatRule: const CareRepeatRule.everyNDays(3)),
        resolvedAt: DateTime(2025, 2, 1),
      )!;
      expect(everyThree.scheduledAt.day, 3);
      final weekly = schedule.createNextTask(
        _task(
          scheduledAt: DateTime(2025, 1, 31, 8, 30),
          repeatRule: CareRepeatRule.weekly({DateTime.monday, DateTime.friday}),
        ),
        resolvedAt: DateTime(2025, 1, 31, 9),
      )!;
      expect(weekly.scheduledAt, DateTime(2025, 2, 3, 8, 30));
    });

    test('月度锚点在短月 clamp，下月恢复原锚点', () {
      const schedule = CareScheduleService();
      final february = schedule.createNextTask(
        _task(repeatRule: const CareRepeatRule.monthly(31)),
        resolvedAt: DateTime(2025, 1, 31, 9),
      )!;
      expect(february.scheduledAt, DateTime(2025, 2, 28, 8, 30, 15));
      final march = schedule.createNextTask(
        february,
        resolvedAt: DateTime(2025, 2, 28, 9),
      )!;
      expect(march.scheduledAt, DateTime(2025, 3, 31, 8, 30, 15));
      final leap = schedule.createNextTask(
        _task(
          scheduledAt: DateTime(2024, 1, 31, 8, 30),
          repeatRule: const CareRepeatRule.monthly(31),
        ),
        resolvedAt: DateTime(2024, 1, 31, 9),
      )!;
      expect(leap.scheduledAt, DateTime(2024, 2, 29, 8, 30));
    });
  });

  group('persisted repositories', () {
    test('PetRecord create/edit/query/soft delete 并在 reopen 后保留', () async {
      final directory = await Directory.systemTemp.createTemp(
        'all-pets-record-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/record.sqlite');
      var database = AppDatabase(NativeDatabase(file));
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      var repository = DriftRecordRepository(database, _recordMapper);
      final record = PetRecord(
        id: 'record-1',
        petId: 'pet-1',
        type: PetRecordType.custom,
        customTypeName: '剪指甲',
        title: '剪指甲',
        content: '已完成',
        occurredAt: DateTime(2025, 1, 20, 10),
        createdAt: DateTime(2025, 1, 21, 11),
      );
      await repository.create(record);
      await repository.update(record.copyWith(content: '已修剪'));
      expect(await repository.byPet('pet-1'), hasLength(1));
      expect(
        await repository.byPetAndRange(
          'pet-1',
          DateTime(2025, 1, 20),
          DateTime(2025, 1, 21),
        ),
        hasLength(1),
      );
      expect(
        (await repository.fetchById('record-1'))!.createdAt,
        isNot(record.occurredAt),
      );
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      await database.verifyOpen();
      repository = DriftRecordRepository(database, _recordMapper);
      expect((await repository.fetchById('record-1'))!.content, '已修剪');
      expect(
        await repository.softDelete('record-1', at: DateTime(2025, 2, 1)),
        isTrue,
      );
      expect(await repository.fetchById('record-1'), isNull);
    });

    test('Reminder create/edit/disable/pin/important/delete 均持久化', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      final repository = DriftReminderRepository(database, _reminderMapper);
      final service = ReminderSchedulingService(
        database,
        _reminderMapper,
        _taskMapper,
        IdGenerator(random: Random(3), clock: () => _baseTime),
        LocalActorIdentityService(
          AppMetadataRepository(database),
          random: Random(4),
        ),
      );
      final reminder = _reminder();
      await service.create(reminder);
      expect(await _count(database, 'care_tasks'), 1);
      final initialTask = await database.select(database.careTasks).getSingle();
      await service.update(
        reminder.copyWith(
          title: '新标题',
          isPinned: true,
          isImportant: true,
          updatedAt: DateTime(2025, 2, 1),
        ),
      );
      var updated = await repository.getById(reminder.id);
      expect(updated!.title, '新标题');
      expect(updated.isPinned, isTrue);
      expect(updated.isImportant, isTrue);
      expect(updated.isEnabled, isTrue);
      final unchangedTask = await database
          .select(database.careTasks)
          .getSingle();
      expect(unchangedTask.id, initialTask.id);
      expect(unchangedTask.status, 'pending');
      expect(await _count(database, 'care_tasks'), 1);

      await service.update(
        updated.copyWith(isEnabled: false, updatedAt: DateTime(2025, 2, 1, 1)),
      );
      updated = await repository.getById(reminder.id);
      expect(updated!.isEnabled, isFalse);
      expect(
        (await database.select(database.careTasks).getSingle()).status,
        'cancelled',
      );
      expect(
        await service.softDelete(reminder.id, DateTime(2025, 2, 2)),
        isTrue,
      );
      expect(await repository.getById(reminder.id), isNull);
    });

    test('CareTask overdue 只在读取时派生', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task(generatedRecordType: null)));
      final repository = DriftCareTaskRepository(database, _taskMapper);
      final fetched = await repository.fetchById('task-1');
      expect(fetched!.status, CareTaskStatus.overdue);
      final raw = await database.select(database.careTasks).getSingle();
      expect(raw.status, 'pending');
    });
  });

  group('completeCareTask transaction', () {
    test('文件数据库 reopen 后保留完成、跳过和照护历史事实', () async {
      final directory = await Directory.systemTemp.createTemp('all-pets-care-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/care.sqlite');
      var database = AppDatabase(NativeDatabase(file));
      var databaseClosed = false;
      Future<void> closeCurrentDatabase() async {
        if (databaseClosed) {
          return;
        }
        await database.close();
        databaseClosed = true;
      }

      addTearDown(closeCurrentDatabase);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      final completedTask = _task(id: 'complete-after-reopen');
      final skippedTask = _task(
        id: 'skip-after-reopen',
        generatedRecordType: null,
      );
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(completedTask));
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(skippedTask));
      final actions = _actionService(database);
      await actions.completeCareTask(
        CompleteCareTaskCommand(
          taskId: 'complete-after-reopen',
          idempotencyKey: 'complete-after-reopen-key',
          note: '重开后保留的完成备注',
          completedAt: DateTime(2025, 1, 31, 9),
        ),
      );
      await actions.skipCareTask(
        taskId: 'skip-after-reopen',
        reason: '重开后保留的跳过原因',
        at: DateTime(2025, 1, 31, 9, 30),
      );
      await closeCurrentDatabase();

      database = AppDatabase(NativeDatabase(file));
      databaseClosed = false;
      await database.verifyOpen();
      final taskRepository = DriftCareTaskRepository(database, _taskMapper);
      final completionRepository = DriftCareCompletionRepository(
        database,
        _completionMapper,
      );
      final restoredCompleted = await taskRepository.fetchById(
        completedTask.id,
      );
      final restoredSkipped = await taskRepository.fetchById(skippedTask.id);
      final restoredCompletion = await completionRepository.byTask(
        completedTask.id,
      );

      expect(restoredCompleted?.status, CareTaskStatus.completed);
      expect(restoredSkipped?.status, CareTaskStatus.skipped);
      expect(restoredSkipped?.skipReason, '重开后保留的跳过原因');
      expect(restoredCompletion?.note, '重开后保留的完成备注');

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          careClockProvider.overrideWithValue(() => DateTime(2025, 1, 31, 10)),
        ],
      );
      addTearDown(container.dispose);
      final historyReady = Completer<void>();
      final subscription = container.listen(careLoopProvider, (_, state) {
        if (state.tasks.length == 2 &&
            state.completions.any((item) => item.taskId == completedTask.id) &&
            !historyReady.isCompleted) {
          historyReady.complete();
        }
      }, fireImmediately: true);
      addTearDown(subscription.close);
      await historyReady.future.timeout(const Duration(seconds: 2));

      final history = container.read(careHistoryTasksProvider);
      expect(
        history.map((task) => task.id),
        containsAll([completedTask.id, skippedTask.id]),
      );
      expect(
        container.read(latestCareCompletionProvider(completedTask.id))?.note,
        '重开后保留的完成备注',
      );
    });

    test('带 Record 完成、同 key 重放幂等、不同 key 不新增事实', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task()));
      final service = _actionService(database);
      const key = 'complete:task-1:1';
      final command = CompleteCareTaskCommand(
        taskId: 'task-1',
        idempotencyKey: key,
        note: '食欲正常',
        completedAt: DateTime(2025, 1, 31, 9),
      );
      final first = await service.completeCareTask(command);
      final replay = await service.completeCareTask(command);
      final secondKey = await service.completeCareTask(
        const CompleteCareTaskCommand(
          taskId: 'task-1',
          idempotencyKey: 'complete:task-1:2',
        ),
      );
      expect(first.outcome, CareActionOutcome.completed);
      expect(replay.completion!.id, first.completion!.id);
      expect(secondKey.outcome, CareActionOutcome.alreadyResolved);
      expect(await _count(database, 'care_completions'), 1);
      expect(await _count(database, 'pet_records'), 1);
      expect(
        (await database.select(database.careTasks).getSingle()).status,
        'completed',
      );
      expect(
        first.completion!.linkedRecordId,
        'care-completion-${first.completion!.id}-record',
      );
    });

    test('无 Record 配置时只创建 Completion', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task(generatedRecordType: null)));
      final result = await _actionService(database).completeCareTask(
        const CompleteCareTaskCommand(
          taskId: 'task-1',
          idempotencyKey: 'no-record',
        ),
      );
      expect(result.completion!.linkedRecordId, isNull);
      expect(await _count(database, 'pet_records'), 0);
      expect(await _count(database, 'care_completions'), 1);
    });

    for (final stage in CareTaskActionStage.values) {
      test('任务事务在 ${stage.name} 失败时全部回滚', () async {
        final database = _memoryDatabase();
        addTearDown(database.close);
        await database.verifyOpen();
        await _insertPet(database, 'pet-1');
        await database
            .into(database.careTasks)
            .insert(_taskMapper.toCompanion(_task()));
        final service = _actionService(
          database,
          beforeStage: (current) async {
            if (current == stage) throw StateError('synthetic-$stage');
          },
        );
        await expectLater(
          service.completeCareTask(
            CompleteCareTaskCommand(
              taskId: 'task-1',
              idempotencyKey: 'rollback-${stage.name}',
            ),
          ),
          throwsStateError,
        );
        expect(await _count(database, 'care_completions'), 0);
        expect(await _count(database, 'pet_records'), 0);
        expect(
          (await database.select(database.careTasks).getSingle()).status,
          'pending',
        );
      });
    }

    test('重复任务仅生成一个下次 occurrence，禁用提醒不生成', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      final reminder = _reminder();
      await database
          .into(database.reminders)
          .insert(_reminderMapper.toCompanion(reminder));
      await database
          .into(database.careTasks)
          .insert(
            _taskMapper.toCompanion(
              _task(
                sourceReminderId: reminder.id,
                repeatRule: const CareRepeatRule.daily(),
              ),
            ),
          );
      final service = _actionService(database);
      final first = await service.completeCareTask(
        const CompleteCareTaskCommand(
          taskId: 'task-1',
          idempotencyKey: 'recurring-1',
        ),
      );
      expect(first.nextTaskCreated, isTrue);
      expect(await _count(database, 'care_tasks'), 2);
      await service.completeCareTask(
        const CompleteCareTaskCommand(
          taskId: 'task-1',
          idempotencyKey: 'recurring-1',
        ),
      );
      expect(await _count(database, 'care_tasks'), 2);

      final next = (await database.select(database.careTasks).get()).firstWhere(
        (row) => row.id != 'task-1',
      );
      await (database.update(database.reminders)
            ..where((row) => row.id.equals(reminder.id)))
          .write(const RemindersCompanion(isEnabled: Value(false)));
      await service.completeCareTask(
        CompleteCareTaskCommand(taskId: next.id, idempotencyKey: 'recurring-2'),
      );
      expect(await _count(database, 'care_tasks'), 2);
    });

    test('关联 Completion 的 Record 物理删除被 FK RESTRICT', () async {
      final database = _memoryDatabase();
      addTearDown(database.close);
      await database.verifyOpen();
      await _insertPet(database, 'pet-1');
      await database
          .into(database.careTasks)
          .insert(_taskMapper.toCompanion(_task()));
      final result = await _actionService(database).completeCareTask(
        const CompleteCareTaskCommand(
          taskId: 'task-1',
          idempotencyKey: 'restrict-record',
        ),
      );
      await expectLater(
        (database.delete(database.petRecords)..where(
              (row) => row.id.equals(result.completion!.linkedRecordId!),
            ))
            .go(),
        throwsA(anything),
      );
    });
  });

  test('删除 Pet 同一事务保留历史事实并修复 currentPetId', () async {
    final database = _memoryDatabase();
    addTearDown(database.close);
    await database.verifyOpen();
    await _insertPet(database, 'pet-1');
    await _insertPet(database, 'pet-2');
    await database
        .into(database.userPreferenceEntries)
        .insert(
          _preferenceMapper.toCompanion(
            UserPreferences.defaults(
              now: _baseTime,
            ).copyWith(currentPetId: 'pet-1'),
          ),
        );
    final reminder = _reminder();
    await database
        .into(database.reminders)
        .insert(_reminderMapper.toCompanion(reminder));
    await database
        .into(database.careTasks)
        .insert(
          _taskMapper.toCompanion(
            _task(
              id: 'pending-task',
              sourceReminderId: reminder.id,
              repeatRule: const CareRepeatRule.daily(),
              generatedRecordType: null,
            ),
          ),
        );
    await database
        .into(database.careTasks)
        .insert(_taskMapper.toCompanion(_task(id: 'completed-task')));
    await _actionService(database).completeCareTask(
      CompleteCareTaskCommand(
        taskId: 'completed-task',
        idempotencyKey: 'pet-delete-history',
      ),
    );
    await PetLifecycleService(
      database,
      LocalActorIdentityService(
        AppMetadataRepository(database),
        random: Random(9),
      ),
    ).deletePet(
      petId: 'pet-1',
      operationId: 'delete-pet-1',
      at: DateTime(2025, 2, 2),
    );

    expect(
      (await (database.select(
        database.pets,
      )..where((row) => row.id.equals('pet-1'))).getSingle()).deletedAt,
      isNotNull,
    );
    final deletedReminder = await database
        .select(database.reminders)
        .getSingle();
    expect(deletedReminder.isEnabled, isFalse);
    expect(deletedReminder.deletedAt, isNotNull);
    final tasks = await database.select(database.careTasks).get();
    expect(
      tasks.firstWhere((row) => row.id == 'pending-task').status,
      'cancelled',
    );
    expect(
      tasks.firstWhere((row) => row.id == 'completed-task').status,
      'completed',
    );
    expect(await _count(database, 'care_completions'), 1);
    expect(await _count(database, 'pet_records'), 1);
    expect(
      (await database.select(database.userPreferenceEntries).getSingle())
          .currentPetId,
      'pet-2',
    );
  });

  test('示例导入幂等，clear 覆盖 v2 四表并删除 localActorId', () async {
    final database = _memoryDatabase();
    addTearDown(database.close);
    await database.verifyOpen();
    final importer = ExampleDataImportService(
      database,
      _petMapper,
      _preferenceMapper,
    );
    expect(await importer.importExamples(), isTrue);
    expect(await importer.importExamples(), isFalse);
    expect(await _count(database, 'pets'), mockPets.length);
    expect(await _count(database, 'care_tasks'), greaterThan(0));
    expect(
      await AppMetadataRepository(database).getValue(metadataLocalActorId),
      isNotNull,
    );
    await DatabaseResetService(database).clearC11Data();
    for (final table in [
      'care_completions',
      'care_tasks',
      'reminders',
      'pet_records',
      'pets',
    ]) {
      expect(await _count(database, table), 0);
    }
    expect(
      await AppMetadataRepository(database).getValue(metadataLocalActorId),
      isNull,
    );
  });

  test('Completion repository 只读查询按 task、key、pet/date', () async {
    final database = _memoryDatabase();
    addTearDown(database.close);
    await database.verifyOpen();
    await _insertPet(database, 'pet-1');
    await database
        .into(database.careTasks)
        .insert(_taskMapper.toCompanion(_task(generatedRecordType: null)));
    await _actionService(database).completeCareTask(
      CompleteCareTaskCommand(
        taskId: 'task-1',
        idempotencyKey: 'read-completion',
        completedAt: DateTime(2025, 1, 31, 9),
      ),
    );
    final repository = DriftCareCompletionRepository(
      database,
      _completionMapper,
    );
    expect(await repository.byTask('task-1'), isNotNull);
    expect(await repository.byIdempotencyKey('read-completion'), isNotNull);
    expect(
      await repository.byPetAndRange(
        'pet-1',
        DateTime(2025, 1, 31),
        DateTime(2025, 2, 1),
      ),
      hasLength(1),
    );
  });
}
