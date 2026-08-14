import 'package:drift/drift.dart';

import '../../../models/pet_reminder.dart';
import '../app_database.dart';
import 'd2_time.dart';
import 'repeat_rule_mapper.dart';

class ReminderRowMapper {
  const ReminderRowMapper();

  PetReminder fromRow(ReminderRow row) => PetReminder(
    id: row.id,
    petId: row.petId,
    reminderType: ReminderTypeX.fromPersistenceCode(row.reminderType),
    title: row.title,
    scheduledAt: readLocal(row.scheduledAt),
    repeatRule: repeatRuleFromColumns(
      kind: row.repeatKind,
      intervalDays: row.repeatIntervalDays,
      weekdaysMask: row.repeatWeekdaysMask,
      monthDay: row.repeatMonthDay,
    ),
    isEnabled: row.isEnabled,
    isPinned: row.isPinned,
    isImportant: row.isImportant,
    createdAt: readLocal(row.createdAt),
    updatedAt: readLocal(row.updatedAt),
    deletedAt: row.deletedAt?.toLocal(),
  );

  RemindersCompanion toCompanion(PetReminder reminder) {
    final repeat = repeatRuleToColumns(reminder.repeatRule);
    return RemindersCompanion.insert(
      id: reminder.id,
      petId: reminder.petId,
      reminderType: reminder.reminderType.persistenceCode,
      title: reminder.title.trim(),
      scheduledAt: normalizeToSecond(reminder.scheduledAt),
      repeatKind: Value(repeat.kind),
      repeatIntervalDays: Value(repeat.intervalDays),
      repeatWeekdaysMask: Value(repeat.weekdaysMask),
      repeatMonthDay: Value(repeat.monthDay),
      isEnabled: Value(reminder.isEnabled),
      isPinned: Value(reminder.isPinned),
      isImportant: Value(reminder.isImportant),
      createdAt: normalizeToSecond(reminder.createdAt),
      updatedAt: normalizeToSecond(reminder.updatedAt),
      deletedAt: Value(
        reminder.deletedAt == null
            ? null
            : normalizeToSecond(reminder.deletedAt!),
      ),
    );
  }
}
