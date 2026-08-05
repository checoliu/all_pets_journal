import 'package:drift/drift.dart';

import 'pets_table.dart';

@DataClassName('UserPreferenceRow')
class UserPreferenceEntries extends Table {
  @override
  String get tableName => 'user_preferences';

  TextColumn get id => text()();

  TextColumn get currentPetId =>
      text().nullable().references(Pets, #id, onDelete: KeyAction.setNull)();

  TextColumn get weightUnitPreference => text()();

  BoolColumn get inAppRemindersEnabled => boolean()();

  BoolColumn get gentleMotionEnabled => boolean()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
