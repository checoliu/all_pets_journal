import 'package:drift/drift.dart';

import '../../../models/care_task.dart';
import '../../../models/pet_record.dart';
import '../app_database.dart';
import 'd2_time.dart';
import 'repeat_rule_mapper.dart';

class CareTaskRowMapper {
  const CareTaskRowMapper();

  CareTask fromRow(CareTaskRow row, {DateTime? now}) {
    var status = CareTaskStatusX.fromPersistenceCode(row.status);
    final localDue = row.dueAt?.toLocal();
    if (status == CareTaskStatus.pending &&
        localDue != null &&
        localDue.isBefore(now ?? DateTime.now().toLocal())) {
      status = CareTaskStatus.overdue;
    }
    return CareTask(
      id: row.id,
      petId: row.petId,
      title: row.title,
      taskType: CareTaskTypeX.fromPersistenceCode(row.taskType),
      scheduledAt: readLocal(row.scheduledAt),
      dueAt: localDue,
      repeatRule: repeatRuleFromColumns(
        kind: row.repeatKind,
        intervalDays: row.repeatIntervalDays,
        weekdaysMask: row.repeatWeekdaysMask,
        monthDay: row.repeatMonthDay,
      ),
      status: status,
      priority: CareTaskPriorityX.fromPersistenceCode(row.priority),
      sourceReminderId: row.sourceReminderId,
      generatedRecordType: row.generatedRecordType == null
          ? null
          : PetRecordTypeX.fromPersistenceCode(row.generatedRecordType!),
      createdAt: readLocal(row.createdAt),
      updatedAt: readLocal(row.updatedAt),
      skipReason: row.skipReason,
      resolvedByLocalActorId: row.resolvedByLocalActorId,
      resolvedAt: row.resolvedAt?.toLocal(),
    );
  }

  CareTasksCompanion toCompanion(CareTask task) {
    final repeat = repeatRuleToColumns(task.repeatRule);
    return CareTasksCompanion.insert(
      id: task.id,
      petId: task.petId,
      taskType: task.taskType.persistenceCode,
      title: task.title.trim(),
      scheduledAt: normalizeToSecond(task.scheduledAt),
      dueAt: Value(task.dueAt == null ? null : normalizeToSecond(task.dueAt!)),
      repeatKind: Value(repeat.kind),
      repeatIntervalDays: Value(repeat.intervalDays),
      repeatWeekdaysMask: Value(repeat.weekdaysMask),
      repeatMonthDay: Value(repeat.monthDay),
      status: Value(task.status.persistenceCode),
      priority: Value(task.priority.persistenceCode),
      sourceReminderId: Value(task.sourceReminderId),
      generatedRecordType: Value(task.generatedRecordType?.persistenceCode),
      skipReason: Value(task.skipReason),
      resolvedByLocalActorId: Value(task.resolvedByLocalActorId),
      resolvedAt: Value(
        task.resolvedAt == null ? null : normalizeToSecond(task.resolvedAt!),
      ),
      createdAt: normalizeToSecond(task.createdAt),
      updatedAt: normalizeToSecond(task.updatedAt),
    );
  }
}
