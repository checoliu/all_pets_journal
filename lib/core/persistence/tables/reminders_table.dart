import 'package:drift/drift.dart';

import 'pets_table.dart';

@TableIndex(
  name: 'reminders_pet_schedule_idx',
  columns: {
    #petId,
    #deletedAt,
    #isEnabled,
    #isPinned,
    #isImportant,
    #scheduledAt,
  },
)
@DataClassName('ReminderRow')
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.restrict)();
  TextColumn get reminderType => text().customConstraint(
    "NOT NULL CHECK (reminder_type IN ('vaccine','deworming','checkup','bathing','medication','nail_trim','water_change','enclosure_cleaning','feeding','drinking','walk','water_quality','lighting_check','custom'))",
  )();
  TextColumn get title => text().customConstraint(
    "NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 60)",
  )();
  DateTimeColumn get scheduledAt => dateTime()();
  TextColumn get repeatKind => text().customConstraint(
    "NOT NULL DEFAULT 'once' CHECK (repeat_kind IN ('once','daily','every_n_days','weekly','monthly'))",
  )();
  IntColumn get repeatIntervalDays => integer().nullable()();
  IntColumn get repeatWeekdaysMask => integer().nullable()();
  IntColumn get repeatMonthDay => integer().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {id, petId},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK ((repeat_kind = 'once' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'daily' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'every_n_days' AND repeat_interval_days >= 1 AND repeat_weekdays_mask IS NULL AND repeat_month_day IS NULL) OR (repeat_kind = 'weekly' AND repeat_interval_days IS NULL AND repeat_weekdays_mask BETWEEN 1 AND 127 AND repeat_month_day IS NULL) OR (repeat_kind = 'monthly' AND repeat_interval_days IS NULL AND repeat_weekdays_mask IS NULL AND repeat_month_day BETWEEN 1 AND 31))",
  ];
}
