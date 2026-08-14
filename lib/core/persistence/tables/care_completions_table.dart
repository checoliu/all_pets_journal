import 'package:drift/drift.dart';

import 'pets_table.dart';
// Drift resolves these referenced table names from imports in customConstraints.
// ignore: unused_import
import 'care_tasks_table.dart';
// ignore: unused_import
import 'pet_records_table.dart';

@TableIndex(
  name: 'care_completions_task_unique_idx',
  columns: {#taskId},
  unique: true,
)
@TableIndex(
  name: 'care_completions_idempotency_unique_idx',
  columns: {#idempotencyKey},
  unique: true,
)
@TableIndex(
  name: 'care_completions_linked_record_unique_idx',
  columns: {#linkedRecordId},
  unique: true,
)
@TableIndex(
  name: 'care_completions_pet_history_idx',
  columns: {#petId, #completedAt},
)
@DataClassName('CareCompletionRow')
class CareCompletions extends Table {
  TextColumn get id => text()();
  TextColumn get taskId => text()();
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.restrict)();
  TextColumn get completedByLocalActorId => text().customConstraint(
    'NOT NULL CHECK (length(trim(completed_by_local_actor_id)) > 0)',
  )();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get linkedRecordId => text().nullable()();
  TextColumn get overrideReason => text().nullable()();
  TextColumn get idempotencyKey => text().customConstraint(
    'NOT NULL CHECK (length(trim(idempotency_key)) > 0)',
  )();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (task_id, pet_id) REFERENCES care_tasks(id, pet_id) ON DELETE RESTRICT',
    'FOREIGN KEY (linked_record_id, pet_id) REFERENCES pet_records(id, pet_id) ON DELETE RESTRICT',
  ];
}
