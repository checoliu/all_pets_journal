import 'dart:io';

import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_completion_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_task_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/reminder_row_mapper.dart';
import 'package:all_pets_journal/models/care_completion.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 9, 2, 8);

void main() {
  test('真实 v3 文件升级 v4 保留数据且旧记录媒体为空', () async {
    final directory = await Directory.systemTemp.createTemp('all-pets-v3-v4-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/migration.sqlite');

    final fixtureDatabase = _V3FixtureDatabase(NativeDatabase(file));
    await fixtureDatabase.verifyOpen();
    await _seedV3(fixtureDatabase);
    await fixtureDatabase.close();

    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    await database.verifyOpen();

    expect(await _userVersion(database), 4);
    expect(await _count(database, 'pets'), 1);
    expect(await _count(database, 'media_assets'), 1);
    expect(await _count(database, 'pet_records'), 1);
    expect(await _count(database, 'reminders'), 1);
    expect(await _count(database, 'care_tasks'), 1);
    expect(await _count(database, 'care_completions'), 1);
    expect(await _count(database, 'user_preferences'), 1);
    expect(await _count(database, 'pet_record_media'), 0);

    final pet = await database.select(database.pets).getSingle();
    expect(pet.avatarMediaId, 'media-avatar-v3');
    final preferences = await database
        .select(database.userPreferenceEntries)
        .getSingle();
    expect(preferences.currentPetId, 'pet-v3');
    expect(preferences.weightUnitPreference, 'g');
    expect(
      (await database.select(database.petRecords).getSingle()).title,
      '早餐',
    );

    await database
        .into(database.petRecordMediaLinks)
        .insert(
          PetRecordMediaLinksCompanion.insert(
            recordId: 'record-v3',
            mediaAssetId: 'media-avatar-v3',
            sortOrder: 0,
            createdAt: _now,
          ),
        );
    expect(await _count(database, 'pet_record_media'), 1);
  });
}

class _V3FixtureDatabase extends AppDatabase {
  _V3FixtureDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createTable(appMetadataEntries);
      await migrator.createTable(mediaAssets);
      await migrator.createTable(pets);
      await migrator.createTable(userPreferenceEntries);
      await migrator.createTable(petRecords);
      await migrator.createTable(reminders);
      await migrator.createTable(careTasks);
      await migrator.createTable(careCompletions);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

Future<void> _seedV3(AppDatabase database) async {
  const petMapper = PetRowMapper();
  const recordMapper = PetRecordRowMapper();
  const reminderMapper = ReminderRowMapper();
  const taskMapper = CareTaskRowMapper();
  const completionMapper = CareCompletionRowMapper();

  await database
      .into(database.mediaAssets)
      .insert(
        MediaAssetsCompanion.insert(
          id: 'media-avatar-v3',
          mediaType: MediaType.image.persistedCode,
          localStorageKey: 'pet_media/media-avatar-v3.png',
          createdAt: _now,
        ),
      );
  final pet = Pet(
    id: 'pet-v3',
    userId: 'user-demo',
    name: '小福',
    species: PetSpecies.cat,
    managementUnit: PetManagementUnit.individual,
    breed: '英短',
    gender: PetGender.unknown,
    currentMetric: '4.2 kg',
    avatarColorValue: 0xffffead8,
    avatarMediaId: 'media-avatar-v3',
    operationId: 'create-pet-v3',
    createdAt: _now,
    updatedAt: _now,
  );
  await database
      .into(database.pets)
      .insert(petMapper.toCompanion(pet, operationId: 'create-pet-v3'));
  await database
      .into(database.userPreferenceEntries)
      .insert(
        UserPreferenceEntriesCompanion.insert(
          id: 'singleton',
          currentPetId: const Value('pet-v3'),
          weightUnitPreference: 'g',
          inAppRemindersEnabled: true,
          gentleMotionEnabled: true,
          createdAt: _now,
          updatedAt: _now,
        ),
      );
  final record = PetRecord(
    id: 'record-v3',
    petId: pet.id,
    type: PetRecordType.feeding,
    title: '早餐',
    content: '主食罐',
    occurredAt: _now,
  );
  await database
      .into(database.petRecords)
      .insert(recordMapper.toCompanion(record));
  final reminder = PetReminder(
    id: 'reminder-v3',
    petId: pet.id,
    reminderType: ReminderType.feeding,
    title: '早餐提醒',
    scheduledAt: _now,
    repeatRule: const CareRepeatRule.daily(),
  );
  await database
      .into(database.reminders)
      .insert(reminderMapper.toCompanion(reminder));
  final task = CareTask(
    id: 'task-v3',
    petId: pet.id,
    title: '早餐',
    taskType: CareTaskType.feeding,
    scheduledAt: _now,
    repeatRule: const CareRepeatRule.daily(),
    status: CareTaskStatus.completed,
    priority: CareTaskPriority.normal,
    sourceReminderId: reminder.id,
    generatedRecordType: PetRecordType.feeding,
    createdAt: _now,
    updatedAt: _now,
    resolvedByLocalActorId: 'local-actor-v3',
    resolvedAt: _now,
  );
  await database.into(database.careTasks).insert(taskMapper.toCompanion(task));
  await database
      .into(database.careCompletions)
      .insert(
        completionMapper.toCompanion(
          CareCompletion(
            id: 'completion-v3',
            taskId: task.id,
            petId: pet.id,
            completedByLocalActorId: 'local-actor-v3',
            completedAt: _now,
            linkedRecordId: record.id,
            idempotencyKey: 'complete-v3',
          ),
        ),
      );
}

Future<int> _count(AppDatabase database, String table) async =>
    (await database
            .customSelect('SELECT COUNT(*) AS value FROM $table')
            .getSingle())
        .read<int>('value');

Future<int> _userVersion(AppDatabase database) async =>
    (await database.customSelect('PRAGMA user_version').getSingle()).read<int>(
      'user_version',
    );
