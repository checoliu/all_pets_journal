import 'package:drift/drift.dart';

@DataClassName('AppMetadataRow')
class AppMetadataEntries extends Table {
  @override
  String get tableName => 'app_metadata';

  TextColumn get key => text()();

  TextColumn get value => text()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
