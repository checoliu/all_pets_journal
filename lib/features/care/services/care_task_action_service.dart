import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/id_generator.dart';
import '../../../core/persistence/local_actor_identity_service.dart';
import '../../../core/persistence/mappers/care_completion_row_mapper.dart';
import '../../../core/persistence/mappers/care_task_row_mapper.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../core/persistence/mappers/pet_record_row_mapper.dart';
import '../../../core/persistence/mappers/reminder_row_mapper.dart';
import '../../../models/care_completion.dart';
import '../../../models/care_task.dart';
import '../../../models/pet_record.dart';
import 'care_action_result.dart';
import 'care_schedule_service.dart';

class CompleteCareTaskCommand {
  const CompleteCareTaskCommand({
    required this.taskId,
    required this.idempotencyKey,
    this.note,
    this.overrideReason,
    this.completedAt,
  });
  final String taskId;
  final String idempotencyKey;
  final String? note;
  final String? overrideReason;
  final DateTime? completedAt;
}

enum CareTaskActionStage {
  beforeRecordInsert,
  beforeCompletionInsert,
  beforeTaskUpdate,
  beforeScheduleAdvance,
}

typedef CareTaskActionHook = Future<void> Function(CareTaskActionStage stage);

class CareTaskActionService {
  const CareTaskActionService({
    required this.database,
    required this.actor,
    required this.ids,
    required this.schedule,
    required this.taskMapper,
    required this.completionMapper,
    required this.recordMapper,
    required this.reminderMapper,
    this.beforeStage,
  });
  final AppDatabase database;
  final LocalActorIdentityService actor;
  final IdGenerator ids;
  final CareScheduleService schedule;
  final CareTaskRowMapper taskMapper;
  final CareCompletionRowMapper completionMapper;
  final PetRecordRowMapper recordMapper;
  final ReminderRowMapper reminderMapper;
  final CareTaskActionHook? beforeStage;

  Future<CareActionResult> completeCareTask(CompleteCareTaskCommand command) =>
      database.transaction(() async {
        final key = command.idempotencyKey.trim();
        if (key.isEmpty) {
          return const CareActionResult(
            outcome: CareActionOutcome.validationError,
            message: '缺少幂等键',
          );
        }
        final replay = await (database.select(
          database.careCompletions,
        )..where((t) => t.idempotencyKey.equals(key))).getSingleOrNull();
        if (replay != null) {
          return CareActionResult(
            outcome: CareActionOutcome.completed,
            message: '操作已保存',
            completion: completionMapper.fromRow(replay),
          );
        }
        final row = await (database.select(
          database.careTasks,
        )..where((t) => t.id.equals(command.taskId))).getSingleOrNull();
        if (row == null) {
          return const CareActionResult(
            outcome: CareActionOutcome.notFound,
            message: '未找到这条照护任务',
          );
        }
        if (row.status != 'pending') {
          return const CareActionResult(
            outcome: CareActionOutcome.alreadyResolved,
            message: '这条任务已经处理过了',
          );
        }
        final pet =
            await (database.select(database.pets)
                  ..where((t) => t.id.equals(row.petId) & t.deletedAt.isNull()))
                .getSingleOrNull();
        if (pet == null) {
          return const CareActionResult(
            outcome: CareActionOutcome.notFound,
            message: '宠物档案已不可用',
          );
        }
        final existingTaskCompletion = await (database.select(
          database.careCompletions,
        )..where((t) => t.taskId.equals(row.id))).getSingleOrNull();
        if (existingTaskCompletion != null) {
          return const CareActionResult(
            outcome: CareActionOutcome.alreadyResolved,
            message: '这条任务已经完成',
          );
        }
        final now = normalizeToSecond(command.completedAt ?? DateTime.now());
        final localActorId = await actor.getOrCreate();
        final completionId = ids.next('completion');
        final recordId = row.generatedRecordType == null
            ? null
            : 'care-completion-$completionId-record';
        if (recordId != null) {
          await beforeStage?.call(CareTaskActionStage.beforeRecordInsert);
          final record = PetRecord(
            id: recordId,
            petId: row.petId,
            type: PetRecordTypeX.fromPersistenceCode(row.generatedRecordType!),
            title: '完成：${row.title}',
            content: _clean(command.note) ?? '由今日照护任务生成',
            occurredAt: now.toLocal(),
            createdAt: now.toLocal(),
            updatedAt: now.toLocal(),
          );
          await database
              .into(database.petRecords)
              .insert(recordMapper.toCompanion(record));
        }
        final completion = CareCompletion(
          id: completionId,
          taskId: row.id,
          petId: row.petId,
          completedByLocalActorId: localActorId,
          completedAt: now.toLocal(),
          note: _clean(command.note),
          linkedRecordId: recordId,
          overrideReason: _clean(command.overrideReason),
          idempotencyKey: key,
          createdAt: now.toLocal(),
        );
        await beforeStage?.call(CareTaskActionStage.beforeCompletionInsert);
        await database
            .into(database.careCompletions)
            .insert(completionMapper.toCompanion(completion));
        await beforeStage?.call(CareTaskActionStage.beforeTaskUpdate);
        final changed =
            await (database.update(database.careTasks)..where(
                  (t) => t.id.equals(row.id) & t.status.equals('pending'),
                ))
                .write(
                  CareTasksCompanion(
                    status: const Value('completed'),
                    resolvedByLocalActorId: Value(localActorId),
                    resolvedAt: Value(now),
                    updatedAt: Value(now),
                  ),
                );
        if (changed != 1) throw StateError('任务状态在事务中已变化');
        await beforeStage?.call(CareTaskActionStage.beforeScheduleAdvance);
        final nextCreated = await _advance(
          taskMapper.fromRow(row, now: now.toLocal()),
          now.toLocal(),
        );
        return CareActionResult(
          outcome: CareActionOutcome.completed,
          message: nextCreated ? '已完成，并生成下一次任务' : '照护任务已完成',
          completion: completion,
          nextTaskCreated: nextCreated,
        );
      });

  Future<CareActionResult> skipCareTask({
    required String taskId,
    required String reason,
    DateTime? at,
  }) => database.transaction(() async {
    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      return const CareActionResult(
        outcome: CareActionOutcome.validationError,
        message: '请选择或填写跳过原因',
      );
    }
    final row = await (database.select(
      database.careTasks,
    )..where((t) => t.id.equals(taskId))).getSingleOrNull();
    if (row == null) {
      return const CareActionResult(
        outcome: CareActionOutcome.notFound,
        message: '未找到这条照护任务',
      );
    }
    if (row.status != 'pending') {
      return const CareActionResult(
        outcome: CareActionOutcome.alreadyResolved,
        message: '这条任务已经处理过了',
      );
    }
    final now = normalizeToSecond(at ?? DateTime.now());
    final actorId = await actor.getOrCreate();
    final changed =
        await (database.update(database.careTasks)
              ..where((t) => t.id.equals(taskId) & t.status.equals('pending')))
            .write(
              CareTasksCompanion(
                status: const Value('skipped'),
                skipReason: Value(cleanReason),
                resolvedByLocalActorId: Value(actorId),
                resolvedAt: Value(now),
                updatedAt: Value(now),
              ),
            );
    if (changed != 1) {
      return const CareActionResult(
        outcome: CareActionOutcome.alreadyResolved,
        message: '这条任务已经处理过了',
      );
    }
    final next = await _advance(
      taskMapper.fromRow(row, now: now.toLocal()),
      now.toLocal(),
    );
    return CareActionResult(
      outcome: CareActionOutcome.skipped,
      message: next ? '已跳过，并保留下一次计划' : '任务已跳过',
      nextTaskCreated: next,
    );
  });

  Future<bool> _advance(CareTask task, DateTime resolvedAt) async {
    if (task.sourceReminderId == null) return false;
    final reminderRow =
        await (database.select(database.reminders)..where(
              (t) =>
                  t.id.equals(task.sourceReminderId!) &
                  t.deletedAt.isNull() &
                  t.isEnabled.equals(true),
            ))
            .getSingleOrNull();
    if (reminderRow == null) return false;
    final reminder = reminderMapper.fromRow(reminderRow);
    final next = schedule.createNextTask(task, resolvedAt: resolvedAt);
    if (next == null) {
      await (database.update(
        database.reminders,
      )..where((t) => t.id.equals(reminder.id))).write(
        RemindersCompanion(
          isEnabled: const Value(false),
          updatedAt: Value(normalizeToSecond(resolvedAt)),
        ),
      );
      return false;
    }
    final scheduledAt = normalizeToSecond(next.scheduledAt);
    final existing =
        await (database.select(database.careTasks)..where(
              (table) =>
                  table.sourceReminderId.equals(next.sourceReminderId!) &
                  table.scheduledAt.equals(scheduledAt),
            ))
            .getSingleOrNull();
    await database
        .into(database.careTasks)
        .insert(taskMapper.toCompanion(next), mode: InsertMode.insertOrIgnore);
    await (database.update(
      database.reminders,
    )..where((t) => t.id.equals(reminder.id))).write(
      RemindersCompanion(
        scheduledAt: Value(normalizeToSecond(next.scheduledAt)),
        updatedAt: Value(normalizeToSecond(resolvedAt)),
      ),
    );
    return existing == null;
  }

  static String? _clean(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}
