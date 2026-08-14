import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../core/persistence/mappers/reminder_row_mapper.dart';
import '../../../core/persistence/tables/reminders_table.dart';
import '../../../models/pet_reminder.dart';
import 'reminder_repository.dart';

class DriftReminderRepository implements PersistedReminderRepository {
  DriftReminderRepository(this.database, this.mapper);
  final AppDatabase database;
  final ReminderRowMapper mapper;
  final List<PetReminder> _cache = [];

  @override
  List<PetReminder> getAll() => List.unmodifiable(_cache);
  @override
  bool addIfAbsent(PetReminder reminder) =>
      throw UnsupportedError('请使用异步 create');
  @override
  bool upsert(PetReminder reminder) => throw UnsupportedError('请使用异步 update');
  @override
  bool delete(String id) => throw UnsupportedError('请使用 softDelete');
  @override
  Stream<List<PetReminder>> watchAll() {
    final query = _activeQuery()
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.isImportant),
        (t) => OrderingTerm.asc(t.scheduledAt),
      ]);
    return query.watch().map((rows) {
      final values = List<PetReminder>.unmodifiable(rows.map(mapper.fromRow));
      _cache
        ..clear()
        ..addAll(values);
      return values;
    });
  }

  @override
  Future<PetReminder?> getById(String id) async {
    final query = _activeQuery()..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : mapper.fromRow(row);
  }

  @override
  Future<PetReminder> create(PetReminder reminder) async {
    await database
        .into(database.reminders)
        .insert(mapper.toCompanion(reminder));
    return (await getById(reminder.id))!;
  }

  @override
  Future<PetReminder> update(PetReminder reminder) async {
    final count =
        await (database.update(database.reminders)
              ..where((t) => t.id.equals(reminder.id) & t.deletedAt.isNull()))
            .write(mapper.toCompanion(reminder));
    if (count != 1) throw StateError('提醒不存在或已删除');
    return (await getById(reminder.id))!;
  }

  @override
  Future<bool> softDelete(String id, {required DateTime at}) async {
    final value = normalizeToSecond(at);
    return await (database.update(
          database.reminders,
        )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
          RemindersCompanion(
            isEnabled: const Value(false),
            deletedAt: Value(value),
            updatedAt: Value(value),
          ),
        ) ==
        1;
  }

  @override
  Future<List<PetReminder>> activeByPet(String petId) async {
    final query = _activeQuery()..where((t) => t.petId.equals(petId));
    return List.unmodifiable((await query.get()).map(mapper.fromRow));
  }

  @override
  Future<List<PetReminder>> upcomingByPet(String petId, DateTime until) async {
    final query = _activeQuery()
      ..where(
        (t) =>
            t.petId.equals(petId) &
            t.isEnabled.equals(true) &
            t.scheduledAt.isSmallerOrEqualValue(normalizeToSecond(until)),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]);
    return List.unmodifiable((await query.get()).map(mapper.fromRow));
  }

  SimpleSelectStatement<Reminders, ReminderRow> _activeQuery() =>
      database.select(database.reminders)..where(
        (t) =>
            t.deletedAt.isNull() &
            t.petId.isInQuery(
              database.selectOnly(database.pets)
                ..addColumns([database.pets.id])
                ..where(database.pets.deletedAt.isNull()),
            ),
      );
}
