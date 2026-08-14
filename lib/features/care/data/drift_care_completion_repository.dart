import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/mappers/care_completion_row_mapper.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../models/care_completion.dart';
import 'care_completion_repository.dart';

class DriftCareCompletionRepository implements CareCompletionRepository {
  DriftCareCompletionRepository(this.database, this.mapper);
  final AppDatabase database;
  final CareCompletionRowMapper mapper;
  final List<CareCompletion> _cache = [];
  @override
  List<CareCompletion> getAll() => List.unmodifiable(_cache);
  @override
  List<CareCompletion> getByTaskId(String taskId) =>
      _cache.where((item) => item.taskId == taskId).toList();
  @override
  Stream<List<CareCompletion>> watchAll() {
    final query = database.select(database.careCompletions)
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]);
    return query.watch().map((rows) {
      final values = List<CareCompletion>.unmodifiable(
        rows.map(mapper.fromRow),
      );
      _cache
        ..clear()
        ..addAll(values);
      return values;
    });
  }

  @override
  Future<CareCompletion?> byTask(String taskId) async {
    final row = await (database.select(
      database.careCompletions,
    )..where((t) => t.taskId.equals(taskId))).getSingleOrNull();
    return row == null ? null : mapper.fromRow(row);
  }

  @override
  Future<CareCompletion?> byIdempotencyKey(String key) async {
    final row = await (database.select(
      database.careCompletions,
    )..where((t) => t.idempotencyKey.equals(key))).getSingleOrNull();
    return row == null ? null : mapper.fromRow(row);
  }

  @override
  Future<List<CareCompletion>> byPetAndRange(
    String petId,
    DateTime start,
    DateTime end,
  ) async {
    final rows =
        await (database.select(database.careCompletions)
              ..where(
                (t) =>
                    t.petId.equals(petId) &
                    t.completedAt.isBiggerOrEqualValue(
                      normalizeToSecond(start),
                    ) &
                    t.completedAt.isSmallerThanValue(normalizeToSecond(end)),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
            .get();
    return List.unmodifiable(rows.map(mapper.fromRow));
  }
}
