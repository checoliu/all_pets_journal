import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/care_completion.dart';
import '../../../models/care_task.dart';
import '../../../models/pet_record.dart';
import '../data/care_completion_repository.dart';
import '../data/care_record_repository.dart';
import '../data/care_task_repository.dart';
import '../data/in_memory_care_completion_repository.dart';
import '../data/in_memory_care_record_repository.dart';
import '../data/in_memory_care_task_repository.dart';
import '../data/mock_care_data.dart';
import '../services/care_schedule_service.dart';

final careClockProvider = Provider<DateTime Function()>(
  (ref) =>
      () => DateTime.now().toLocal(),
);

final careDemoSeedProvider = Provider<CareDemoSeed>((ref) {
  return buildCareDemoSeed(ref.watch(careClockProvider)());
});

final careTaskRepositoryProvider = Provider<CareTaskRepository>((ref) {
  return InMemoryCareTaskRepository(ref.watch(careDemoSeedProvider).tasks);
});

final careCompletionRepositoryProvider = Provider<CareCompletionRepository>((
  ref,
) {
  return InMemoryCareCompletionRepository(
    ref.watch(careDemoSeedProvider).completions,
  );
});

final careRecordRepositoryProvider = Provider<CareRecordRepository>((ref) {
  return InMemoryCareRecordRepository(ref.watch(careDemoSeedProvider).records);
});

final careScheduleServiceProvider = Provider<CareScheduleService>((ref) {
  return const CareScheduleService();
});

enum CareActionOutcome {
  completed,
  skipped,
  duplicateWarning,
  overrideReasonRequired,
  validationError,
  alreadyResolved,
  notFound,
  busy,
}

class DuplicateCareWarning {
  const DuplicateCareWarning({
    required this.ruleLabel,
    required this.lastCompletion,
  });

  final String ruleLabel;
  final CareCompletion lastCompletion;
}

class CareActionResult {
  const CareActionResult({
    required this.outcome,
    required this.message,
    this.warning,
    this.completion,
    this.nextTaskCreated = false,
  });

  final CareActionOutcome outcome;
  final String message;
  final DuplicateCareWarning? warning;
  final CareCompletion? completion;
  final bool nextTaskCreated;

  bool get isSuccess =>
      outcome == CareActionOutcome.completed ||
      outcome == CareActionOutcome.skipped;
}

class CareLoopState {
  const CareLoopState({
    required this.tasks,
    required this.completions,
    required this.generatedRecords,
    this.processingTaskIds = const {},
  });

  final List<CareTask> tasks;
  final List<CareCompletion> completions;
  final List<PetRecord> generatedRecords;
  final Set<String> processingTaskIds;

  CareLoopState copyWith({
    List<CareTask>? tasks,
    List<CareCompletion>? completions,
    List<PetRecord>? generatedRecords,
    Set<String>? processingTaskIds,
  }) {
    return CareLoopState(
      tasks: tasks ?? this.tasks,
      completions: completions ?? this.completions,
      generatedRecords: generatedRecords ?? this.generatedRecords,
      processingTaskIds: processingTaskIds ?? this.processingTaskIds,
    );
  }
}

class CareLoopNotifier extends Notifier<CareLoopState> {
  late CareTaskRepository _taskRepository;
  late CareCompletionRepository _completionRepository;
  late CareRecordRepository _recordRepository;
  late CareScheduleService _scheduleService;
  late DateTime Function() _clock;

  @override
  CareLoopState build() {
    _taskRepository = ref.watch(careTaskRepositoryProvider);
    _completionRepository = ref.watch(careCompletionRepositoryProvider);
    _recordRepository = ref.watch(careRecordRepositoryProvider);
    _scheduleService = ref.watch(careScheduleServiceProvider);
    _clock = ref.watch(careClockProvider);
    _markOverdue(_clock());
    return _snapshot();
  }

  DuplicateCareWarning? duplicateWarningFor(String taskId, [DateTime? at]) {
    final task = _taskRepository.getById(taskId);
    if (task == null) {
      return null;
    }
    final now = at ?? _clock();
    final candidates = _completionRepository.getAll().where((completion) {
      if (completion.petId != task.petId ||
          completion.completedAt.isAfter(now)) {
        return false;
      }
      final completedTask = _taskRepository.getById(completion.taskId);
      if (completedTask == null) {
        return false;
      }
      switch (task.taskType) {
        case CareTaskType.feeding:
          return completedTask.taskType == CareTaskType.feeding &&
              now.difference(completion.completedAt) <=
                  const Duration(minutes: 30);
        case CareTaskType.medication:
          return completion.taskId == task.id;
        case CareTaskType.deworming:
          return completedTask.taskType == CareTaskType.deworming &&
              _sameLocalDay(completion.completedAt, now);
        default:
          return false;
      }
    }).toList()..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    if (candidates.isEmpty) {
      return null;
    }
    final ruleLabel = switch (task.taskType) {
      CareTaskType.feeding => '30 分钟内已有喂食记录',
      CareTaskType.medication => '同一计划任务已有用药记录',
      CareTaskType.deworming => '当天已有驱虫记录',
      _ => '',
    };
    return DuplicateCareWarning(
      ruleLabel: ruleLabel,
      lastCompletion: candidates.first,
    );
  }

  CareActionResult completeTask({
    required String taskId,
    String? note,
    bool force = false,
    String? overrideReason,
  }) {
    final task = _taskRepository.getById(taskId);
    if (task == null) {
      return const CareActionResult(
        outcome: CareActionOutcome.notFound,
        message: '未找到这条照护任务',
      );
    }
    if (state.processingTaskIds.contains(taskId)) {
      return const CareActionResult(
        outcome: CareActionOutcome.busy,
        message: '正在保存，请稍候',
      );
    }

    final now = _clock();
    final warning = duplicateWarningFor(taskId, now);
    if (warning != null && !force) {
      return CareActionResult(
        outcome: CareActionOutcome.duplicateWarning,
        message: warning.ruleLabel,
        warning: warning,
      );
    }
    final cleanOverrideReason = overrideReason?.trim();
    if (warning != null && force && (cleanOverrideReason?.isEmpty ?? true)) {
      return CareActionResult(
        outcome: CareActionOutcome.overrideReasonRequired,
        message: '强制继续需要填写原因',
        warning: warning,
      );
    }
    if (warning == null &&
        task.status != CareTaskStatus.pending &&
        task.status != CareTaskStatus.overdue) {
      return const CareActionResult(
        outcome: CareActionOutcome.alreadyResolved,
        message: '这条任务已经处理过了',
      );
    }

    _setProcessing(taskId, true);
    final completionId =
        'completion-$taskId-${_completionRepository.getAll().length + 1}';
    var completion = CareCompletion(
      id: completionId,
      taskId: taskId,
      petId: task.petId,
      completedBy: '我',
      completedAt: now,
      note: _cleanOptional(note),
      overrideReason: warning == null ? null : cleanOverrideReason,
    );
    if (!_completionRepository.addIfAbsent(completion)) {
      _setProcessing(taskId, false);
      return const CareActionResult(
        outcome: CareActionOutcome.busy,
        message: '操作已保存，请勿重复提交',
      );
    }

    if (task.generatedRecordType != null) {
      final record = PetRecord(
        id: 'care-record-$completionId',
        petId: task.petId,
        type: task.generatedRecordType!,
        title: '完成：${task.title}',
        content: _cleanOptional(note) ?? '由今日照护任务生成',
        occurredAt: now,
      );
      if (_recordRepository.addIfAbsent(record)) {
        completion = completion.copyWith(linkedRecordId: record.id);
        _completionRepository.upsert(completion);
      }
    }

    _taskRepository.upsert(
      task.copyWith(
        status: CareTaskStatus.completed,
        updatedAt: now,
        resolvedAt: now,
        resolvedBy: '我',
      ),
    );
    final nextTaskCreated = _createNextTask(task, now);
    _sync(processingTaskIds: {});
    return CareActionResult(
      outcome: CareActionOutcome.completed,
      message: nextTaskCreated ? '已完成，并生成下一次任务' : '照护任务已完成',
      completion: completion,
      nextTaskCreated: nextTaskCreated,
    );
  }

  CareActionResult skipTask({required String taskId, required String reason}) {
    final task = _taskRepository.getById(taskId);
    if (task == null) {
      return const CareActionResult(
        outcome: CareActionOutcome.notFound,
        message: '未找到这条照护任务',
      );
    }
    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      return const CareActionResult(
        outcome: CareActionOutcome.validationError,
        message: '请选择或填写跳过原因',
      );
    }
    if (task.status != CareTaskStatus.pending &&
        task.status != CareTaskStatus.overdue) {
      return const CareActionResult(
        outcome: CareActionOutcome.alreadyResolved,
        message: '这条任务已经处理过了',
      );
    }

    final now = _clock();
    _taskRepository.upsert(
      task.copyWith(
        status: CareTaskStatus.skipped,
        skipReason: cleanReason,
        resolvedAt: now,
        resolvedBy: '我',
        updatedAt: now,
      ),
    );
    final nextTaskCreated = _createNextTask(task, now);
    _sync();
    return CareActionResult(
      outcome: CareActionOutcome.skipped,
      message: nextTaskCreated ? '已跳过，并保留下一次计划' : '任务已跳过',
      nextTaskCreated: nextTaskCreated,
    );
  }

  void refreshOverdue() {
    _markOverdue(_clock());
    _sync();
  }

  bool _createNextTask(CareTask task, DateTime resolvedAt) {
    final nextTask = _scheduleService.createNextTask(
      task,
      resolvedAt: resolvedAt,
    );
    return nextTask != null && _taskRepository.addIfAbsent(nextTask);
  }

  void _markOverdue(DateTime now) {
    for (final task in _taskRepository.getAll()) {
      if (task.status == CareTaskStatus.pending &&
          task.dueAt != null &&
          task.dueAt!.isBefore(now)) {
        _taskRepository.upsert(
          task.copyWith(status: CareTaskStatus.overdue, updatedAt: now),
        );
      }
    }
  }

  void _setProcessing(String taskId, bool isProcessing) {
    final ids = {...state.processingTaskIds};
    if (isProcessing) {
      ids.add(taskId);
    } else {
      ids.remove(taskId);
    }
    state = state.copyWith(processingTaskIds: Set.unmodifiable(ids));
  }

  void _sync({Set<String>? processingTaskIds}) {
    state = _snapshot(processingTaskIds: processingTaskIds);
  }

  CareLoopState _snapshot({Set<String>? processingTaskIds}) {
    return CareLoopState(
      tasks: List.unmodifiable(_taskRepository.getAll()),
      completions: List.unmodifiable(_completionRepository.getAll()),
      generatedRecords: List.unmodifiable(_recordRepository.getAll()),
      processingTaskIds: Set.unmodifiable(
        processingTaskIds ?? const <String>{},
      ),
    );
  }

  static bool _sameLocalDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String? _cleanOptional(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}

final careLoopProvider = NotifierProvider<CareLoopNotifier, CareLoopState>(
  CareLoopNotifier.new,
);

enum CareTaskScope { currentPet, allPets }

class CareTaskScopeNotifier extends Notifier<CareTaskScope> {
  @override
  CareTaskScope build() => CareTaskScope.currentPet;

  void showCurrentPet() => state = CareTaskScope.currentPet;

  void showAllPets() => state = CareTaskScope.allPets;

  void toggle() {
    state = state == CareTaskScope.currentPet
        ? CareTaskScope.allPets
        : CareTaskScope.currentPet;
  }
}

final careTaskScopeProvider =
    NotifierProvider<CareTaskScopeNotifier, CareTaskScope>(
      CareTaskScopeNotifier.new,
    );
