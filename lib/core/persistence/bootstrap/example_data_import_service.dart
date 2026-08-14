import 'dart:async';

import 'package:drift/drift.dart';

import '../../../data/mock/mock_data.dart';
import '../../../models/pet.dart';
import '../../../models/care_task.dart';
import '../../../models/care_completion.dart';
import '../../../models/user_preferences.dart';
import '../../../models/pet_reminder.dart';
import '../../persistence/local_actor_identity_service.dart';
import '../../persistence/app_database.dart';
import '../../persistence/database_constants.dart';
import '../../persistence/mappers/pet_row_mapper.dart';
import '../../persistence/mappers/pet_record_row_mapper.dart';
import '../../persistence/mappers/reminder_row_mapper.dart';
import '../../persistence/mappers/care_task_row_mapper.dart';
import '../../persistence/mappers/care_completion_row_mapper.dart';
import '../../../features/care/data/mock_care_data.dart';
import '../../persistence/mappers/user_preference_row_mapper.dart';
import '../repositories/app_metadata_repository.dart';

typedef BeforeExamplePetInsert = FutureOr<void> Function(int index, Pet pet);

class ExampleDataImportService {
  const ExampleDataImportService(
    this._database,
    this._petMapper,
    this._preferenceMapper,
  );

  final AppDatabase _database;
  final PetRowMapper _petMapper;
  final UserPreferenceRowMapper _preferenceMapper;

  Future<bool> importExamples({BeforeExamplePetInsert? beforeInsert}) {
    return _database.transaction(() async {
      final metadata = AppMetadataRepository(_database);
      if (await metadata.getBool(metadataExampleDataImported)) {
        return false;
      }
      final activeCount =
          await (_database.selectOnly(_database.pets)
                ..addColumns([_database.pets.id.count()])
                ..where(_database.pets.deletedAt.isNull()))
              .map((row) => row.read(_database.pets.id.count()) ?? 0)
              .getSingle();
      if (activeCount > 0) {
        return false;
      }

      final now = DateTime.now().toLocal();
      for (var index = 0; index < mockPets.length; index++) {
        final source = mockPets[index];
        await beforeInsert?.call(index, source);
        final pet = source.copyWith(
          createdAt: now,
          updatedAt: now,
          operationId: 'example-v$schemaSeedVersion-${source.id}',
        );
        await _database
            .into(_database.pets)
            .insert(
              _petMapper.toCompanion(pet, operationId: pet.operationId),
              mode: InsertMode.insertOrIgnore,
            );
      }

      const recordMapper = PetRecordRowMapper();
      for (final record in mockRecords) {
        await _database
            .into(_database.petRecords)
            .insert(
              recordMapper.toCompanion(record),
              mode: InsertMode.insertOrIgnore,
            );
      }
      const reminderMapper = ReminderRowMapper();
      for (final reminder in mockReminders) {
        await _database
            .into(_database.reminders)
            .insert(
              reminderMapper.toCompanion(reminder),
              mode: InsertMode.insertOrIgnore,
            );
      }
      final careSeed = buildCareDemoSeed(now);
      final localActorId = await LocalActorIdentityService(
        metadata,
      ).getOrCreate();
      const taskMapper = CareTaskRowMapper();
      const completionMapper = CareCompletionRowMapper();
      for (final task in careSeed.tasks) {
        if (task.sourceReminderId != null) {
          final hiddenSource = PetReminder(
            id: task.sourceReminderId!,
            petId: task.petId,
            reminderType: ReminderType.custom,
            title: task.title,
            scheduledAt: task.scheduledAt,
            repeatRule: task.repeatRule,
            isEnabled: false,
            createdAt: task.createdAt,
            updatedAt: now,
            deletedAt: now,
          );
          await _database
              .into(_database.reminders)
              .insert(
                reminderMapper.toCompanion(hiddenSource),
                mode: InsertMode.insertOrIgnore,
              );
        }
        final persistedTask = task.copyWith(
          status: task.status == CareTaskStatus.overdue
              ? CareTaskStatus.pending
              : task.status,
          resolvedByLocalActorId: task.resolvedAt == null ? null : localActorId,
        );
        await _database
            .into(_database.careTasks)
            .insert(
              taskMapper.toCompanion(persistedTask),
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (final record in careSeed.records) {
        await _database
            .into(_database.petRecords)
            .insert(
              recordMapper.toCompanion(record),
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (final completion in careSeed.completions) {
        final persistedCompletion = CareCompletion(
          id: completion.id,
          taskId: completion.taskId,
          petId: completion.petId,
          completedByLocalActorId: localActorId,
          completedAt: completion.completedAt,
          note: completion.note,
          linkedRecordId: completion.linkedRecordId,
          overrideReason: completion.overrideReason,
          idempotencyKey: completion.idempotencyKey,
          createdAt: completion.createdAt,
        );
        await _database
            .into(_database.careCompletions)
            .insert(
              completionMapper.toCompanion(persistedCompletion),
              mode: InsertMode.insertOrIgnore,
            );
      }

      final preferences = UserPreferences.defaults(
        now: now,
      ).copyWith(currentPetId: mockPets.first.id);
      await _database
          .into(_database.userPreferenceEntries)
          .insertOnConflictUpdate(_preferenceMapper.toCompanion(preferences));
      await metadata.setBool(metadataExampleDataImported, true, now: now);
      await metadata.setBool(metadataFirstLaunchCompleted, true, now: now);
      await metadata.setValue(
        metadataSchemaSeedVersion,
        schemaSeedVersion.toString(),
        now: now,
      );
      return true;
    });
  }
}
