import 'package:drift/drift.dart';

import '../../../models/care_completion.dart';
import '../app_database.dart';
import 'd2_time.dart';

class CareCompletionRowMapper {
  const CareCompletionRowMapper();

  CareCompletion fromRow(CareCompletionRow row) => CareCompletion(
    id: row.id,
    taskId: row.taskId,
    petId: row.petId,
    completedByLocalActorId: row.completedByLocalActorId,
    completedAt: readLocal(row.completedAt),
    note: row.note,
    linkedRecordId: row.linkedRecordId,
    overrideReason: row.overrideReason,
    idempotencyKey: row.idempotencyKey,
    createdAt: readLocal(row.createdAt),
  );

  CareCompletionsCompanion toCompanion(CareCompletion completion) =>
      CareCompletionsCompanion.insert(
        id: completion.id,
        taskId: completion.taskId,
        petId: completion.petId,
        completedByLocalActorId: completion.completedByLocalActorId,
        completedAt: normalizeToSecond(completion.completedAt),
        note: Value(_clean(completion.note)),
        linkedRecordId: Value(completion.linkedRecordId),
        overrideReason: Value(_clean(completion.overrideReason)),
        idempotencyKey: completion.idempotencyKey.trim(),
        createdAt: normalizeToSecond(completion.createdAt),
      );

  static String? _clean(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}
