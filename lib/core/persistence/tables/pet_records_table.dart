import 'package:drift/drift.dart';

import 'pets_table.dart';

@TableIndex(
  name: 'pet_records_pet_timeline_idx',
  columns: {#petId, #deletedAt, #occurredAt, #id},
)
@TableIndex(
  name: 'pet_records_pet_type_history_idx',
  columns: {#petId, #recordType, #deletedAt, #occurredAt},
)
@DataClassName('PetRecordRow')
class PetRecords extends Table {
  TextColumn get id => text()();
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.restrict)();
  TextColumn get recordType => text().customConstraint(
    "NOT NULL CHECK (record_type IN ('daily_note','feeding','drinking','elimination','weight','health','vaccine','deworming','medication','walk','cage_cleaning','molt','water_temperature','water_change','water_quality','aquarium_cleaning','temperature','humidity','shed','lighting_check','activity','custom'))",
  )();
  TextColumn get title => text().customConstraint(
    "NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100)",
  )();
  TextColumn get content => text().nullable()();
  TextColumn get customTypeName => text().nullable()();
  TextColumn get valueLabel => text().nullable()();
  RealColumn get weightValue => real().nullable()();
  TextColumn get weightUnit => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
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
    "CHECK ((record_type = 'custom' AND custom_type_name IS NOT NULL AND length(trim(custom_type_name)) BETWEEN 1 AND 20) OR (record_type <> 'custom' AND custom_type_name IS NULL))",
    "CHECK ((record_type = 'weight' AND weight_value > 0 AND weight_unit IN ('kg','g')) OR (record_type <> 'weight' AND weight_value IS NULL AND weight_unit IS NULL))",
    'CHECK (value_label IS NULL OR length(trim(value_label)) BETWEEN 1 AND 100)',
  ];
}
