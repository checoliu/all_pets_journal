import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/id_generator.dart';
import '../../../core/persistence/local_actor_identity_service.dart';
import '../../../core/persistence/mappers/care_task_row_mapper.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../core/persistence/mappers/reminder_row_mapper.dart';
import '../../../models/care_task.dart';
import '../../../models/pet_record.dart';
import '../../../models/pet_reminder.dart';

class ReminderSchedulingService {
  const ReminderSchedulingService(
    this.database,
    this.reminderMapper,
    this.taskMapper,
    this.ids,
    this.actor,
  );
  final AppDatabase database;
  final ReminderRowMapper reminderMapper;
  final CareTaskRowMapper taskMapper;
  final IdGenerator ids;
  final LocalActorIdentityService actor;

  Future<PetReminder> create(PetReminder reminder) =>
      database.transaction(() async {
        final pet =
            await (database.select(database.pets)..where(
                  (t) => t.id.equals(reminder.petId) & t.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (pet == null) {
          throw StateError('提醒所属宠物不存在');
        }
        await database
            .into(database.reminders)
            .insert(reminderMapper.toCompanion(reminder));
        if (reminder.isEnabled) {
          await _insertOccurrence(reminder, reminder.scheduledAt);
        }
        return reminder;
      });

  Future<PetReminder> update(PetReminder reminder) => database.transaction(
    () async {
      final existingRow =
          await (database.select(database.reminders)
                ..where((t) => t.id.equals(reminder.id) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (existingRow == null) {
        throw StateError('提醒不存在');
      }
      final existing = reminderMapper.fromRow(existingRow);
      final requiresReschedule = _requiresReschedule(existing, reminder);
      final now = normalizeToSecond(DateTime.now());
      if (requiresReschedule) {
        final localActorId = await actor.getOrCreate();
        await (database.update(database.careTasks)..where(
              (t) =>
                  t.sourceReminderId.equals(reminder.id) &
                  t.status.equals('pending'),
            ))
            .write(
              CareTasksCompanion(
                status: const Value('cancelled'),
                resolvedByLocalActorId: Value(localActorId),
                resolvedAt: Value(now),
                updatedAt: Value(now),
              ),
            );
      }
      final count =
          await (database.update(database.reminders)
                ..where((t) => t.id.equals(reminder.id) & t.deletedAt.isNull()))
              .write(reminderMapper.toCompanion(reminder));
      if (count != 1) {
        throw StateError('提醒不存在');
      }
      if (requiresReschedule && reminder.isEnabled) {
        await _insertOccurrence(reminder, reminder.scheduledAt);
      }
      return reminder;
    },
  );

  bool _requiresReschedule(PetReminder before, PetReminder after) {
    if (before.isEnabled != after.isEnabled ||
        normalizeToSecond(before.scheduledAt) !=
            normalizeToSecond(after.scheduledAt)) {
      return true;
    }
    final beforeRule = before.repeatRule;
    final afterRule = after.repeatRule;
    return beforeRule.frequency != afterRule.frequency ||
        beforeRule.intervalDays != afterRule.intervalDays ||
        beforeRule.monthDay != afterRule.monthDay ||
        beforeRule.weekdays.length != afterRule.weekdays.length ||
        !beforeRule.weekdays.containsAll(afterRule.weekdays);
  }

  Future<bool> softDelete(String id, DateTime at) async {
    final localActorId = await actor.getOrCreate();
    return database.transaction(() async {
      final when = normalizeToSecond(at);
      final changed =
          await (database.update(
            database.reminders,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            RemindersCompanion(
              isEnabled: const Value(false),
              deletedAt: Value(when),
              updatedAt: Value(when),
            ),
          );
      await (database.update(database.careTasks)..where(
            (t) => t.sourceReminderId.equals(id) & t.status.equals('pending'),
          ))
          .write(
            CareTasksCompanion(
              status: const Value('cancelled'),
              resolvedByLocalActorId: Value(localActorId),
              resolvedAt: Value(when),
              updatedAt: Value(when),
            ),
          );
      return changed == 1;
    });
  }

  Future<void> _insertOccurrence(
    PetReminder reminder,
    DateTime scheduledAt,
  ) async {
    final task = CareTask(
      id: ids.next('care'),
      petId: reminder.petId,
      title: reminder.title,
      taskType: _taskType(reminder.reminderType),
      scheduledAt: scheduledAt,
      dueAt: scheduledAt.add(const Duration(hours: 1)),
      repeatRule: reminder.repeatRule,
      status: CareTaskStatus.pending,
      priority: reminder.isImportant
          ? CareTaskPriority.high
          : CareTaskPriority.normal,
      sourceReminderId: reminder.id,
      generatedRecordType: _recordType(reminder.reminderType),
      createdAt: reminder.createdAt,
      updatedAt: reminder.updatedAt,
    );
    await database
        .into(database.careTasks)
        .insert(taskMapper.toCompanion(task), mode: InsertMode.insertOrIgnore);
  }

  CareTaskType _taskType(ReminderType type) => switch (type) {
    ReminderType.feeding => CareTaskType.feeding,
    ReminderType.drinking => CareTaskType.drinking,
    ReminderType.deworming => CareTaskType.deworming,
    ReminderType.medication => CareTaskType.medication,
    ReminderType.walk => CareTaskType.walk,
    ReminderType.waterChange => CareTaskType.waterChange,
    ReminderType.enclosureCleaning => CareTaskType.cageCleaning,
    ReminderType.waterQuality => CareTaskType.waterQuality,
    ReminderType.lightingCheck => CareTaskType.lightingCheck,
    _ => CareTaskType.custom,
  };

  PetRecordType? _recordType(ReminderType type) => switch (type) {
    ReminderType.feeding => PetRecordType.feeding,
    ReminderType.drinking => PetRecordType.drinking,
    ReminderType.deworming => PetRecordType.deworming,
    ReminderType.medication => PetRecordType.medication,
    ReminderType.walk => PetRecordType.walk,
    ReminderType.waterChange => PetRecordType.waterChange,
    ReminderType.enclosureCleaning => PetRecordType.cageCleaning,
    ReminderType.waterQuality => PetRecordType.waterQuality,
    ReminderType.lightingCheck => PetRecordType.lightingCheck,
    _ => null,
  };
}
