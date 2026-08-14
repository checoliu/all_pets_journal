import 'package:drift/drift.dart';

import 'pets_table.dart';
// Drift resolves the referenced table name from this import in customConstraints.
// ignore: unused_import
import 'reminders_table.dart';

@TableIndex(
  name: 'care_tasks_pet_status_schedule_idx',
  columns: {#petId, #status, #scheduledAt},
)
@TableIndex(name: 'care_tasks_status_due_idx', columns: {#status, #dueAt})
@TableIndex(
  name: 'care_tasks_pet_history_idx',
  columns: {#petId, #status, #resolvedAt},
)
@TableIndex(
  name: 'care_tasks_reminder_occurrence_unique_idx',
  columns: {#sourceReminderId, #scheduledAt},
  unique: true,
)
@DataClassName('CareTaskRow')
class CareTasks extends Table {
  TextColumn get id => text()();
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.restrict)();
  TextColumn get taskType => text().customConstraint(
    "NOT NULL CHECK (task_type IN ('feeding','drinking','elimination_observation','deworming','medication','walk','weight','cage_cleaning','health_observation','water_temperature','water_quality','water_change','temperature','humidity','lighting_check','activity_observation','custom'))",
  )();
  TextColumn get title => text().customConstraint(
    "NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100)",
  )();
  DateTimeColumn get scheduledAt => dateTime()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  TextColumn get repeatKind => text().withDefault(const Constant('once'))();
  IntColumn get repeatIntervalDays => integer().nullable()();
  IntColumn get repeatWeekdaysMask => integer().nullable()();
  IntColumn get repeatMonthDay => integer().nullable()();
  TextColumn get status => text().customConstraint(
    "NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','completed','skipped','cancelled'))",
  )();
  TextColumn get priority => text().customConstraint(
    "NOT NULL DEFAULT 'normal' CHECK (priority IN ('low','normal','high'))",
  )();
  TextColumn get sourceReminderId => text().nullable()();
  TextColumn get generatedRecordType => text().nullable()();
  TextColumn get skipReason => text().nullable()();
  TextColumn get resolvedByLocalActorId => text().nullable()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {id, petId},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK ((repeat_kind = 'once' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'daily' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'every_n_days' AND repeat_interval_days >= 1 AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'weekly' AND repeat_interval_days IS NULL AND repeat_weekdays_mask BETWEEN 1 AND 127 AND repeat_month_day IS NULL) OR (repeat_kind = 'monthly' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day BETWEEN 1 AND 31))",
    'CHECK (due_at IS NULL OR due_at >= scheduled_at)',
    "CHECK (generated_record_type IS NULL OR generated_record_type IN ('daily_note','feeding','drinking','elimination','weight','health','vaccine','deworming','medication','walk','cage_cleaning','molt','water_temperature','water_change','water_quality','aquarium_cleaning','temperature','humidity','shed','lighting_check','activity','custom'))",
    "CHECK ((repeat_kind = 'once') OR source_reminder_id IS NOT NULL)",
    "CHECK ((status = 'pending' AND skip_reason IS NULL AND resolved_by_local_actor_id IS NULL AND resolved_at IS NULL) OR (status = 'completed' AND skip_reason IS NULL AND length(trim(resolved_by_local_actor_id)) > 0 AND resolved_at IS NOT NULL) OR (status = 'skipped' AND length(trim(skip_reason)) > 0 AND length(trim(resolved_by_local_actor_id)) > 0 AND resolved_at IS NOT NULL) OR (status = 'cancelled' AND skip_reason IS NULL AND length(trim(resolved_by_local_actor_id)) > 0 AND resolved_at IS NOT NULL))",
    'FOREIGN KEY (source_reminder_id, pet_id) REFERENCES reminders(id, pet_id) ON DELETE RESTRICT',
  ];
}
