import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/mappers/care_task_row_mapper.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../models/care_task.dart';
import 'care_task_repository.dart';

class DriftCareTaskRepository implements CareTaskRepository {
  DriftCareTaskRepository(this.database, this.mapper);
  final AppDatabase database;
  final CareTaskRowMapper mapper;
  final List<CareTask> _cache = [];
  @override
  List<CareTask> getAll() => List.unmodifiable(_cache);
  @override
  CareTask? getById(String id) {
    for (final task in _cache) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  Stream<List<CareTask>> watchAll() {
    final query = database.select(database.careTasks)
      ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]);
    return query.watch().map((rows) {
      final values = List<CareTask>.unmodifiable(rows.map(mapper.fromRow));
      _cache
        ..clear()
        ..addAll(values);
      return values;
    });
  }

  @override
  Future<CareTask?> fetchById(String id) async {
    final row = await (database.select(
      database.careTasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : mapper.fromRow(row);
  }

  @override
  Future<CareTask> create(CareTask task) async {
    await database.into(database.careTasks).insert(mapper.toCompanion(task));
    return (await fetchById(task.id))!;
  }

  @override
  Future<List<CareTask>> pendingByPet(String petId) async {
    final rows =
        await (database.select(database.careTasks)
              ..where((t) => t.petId.equals(petId) & t.status.equals('pending'))
              ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]))
            .get();
    return List.unmodifiable(rows.map(mapper.fromRow));
  }

  @override
  Future<List<CareTask>> dueBefore(DateTime until) async {
    final rows =
        await (database.select(database.careTasks)
              ..where(
                (t) =>
                    t.status.equals('pending') &
                    t.dueAt.isSmallerThanValue(normalizeToSecond(until)),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]))
            .get();
    return List.unmodifiable(rows.map(mapper.fromRow));
  }
}
