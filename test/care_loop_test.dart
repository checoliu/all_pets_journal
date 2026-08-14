import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_record_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_task_repository.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/care/services/care_schedule_service.dart';
import 'package:all_pets_journal/models/care_completion.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 26, 10);

CareTask _task({
  String id = 'task-1',
  String petId = 'pet-cat',
  CareTaskType type = CareTaskType.custom,
  CareTaskStatus status = CareTaskStatus.pending,
  DateTime? scheduledAt,
  DateTime? dueAt,
  CareRepeatRule? repeatRule,
  PetRecordType? recordType,
  String? sourceReminderId,
}) {
  final schedule = scheduledAt ?? _fixedNow.add(const Duration(hours: 1));
  return CareTask(
    id: id,
    petId: petId,
    title: '测试任务 $id',
    taskType: type,
    scheduledAt: schedule,
    dueAt: dueAt ?? schedule.add(const Duration(minutes: 30)),
    repeatRule: repeatRule,
    status: status,
    priority: CareTaskPriority.normal,
    sourceReminderId: sourceReminderId,
    generatedRecordType: recordType,
    createdAt: _fixedNow.subtract(const Duration(days: 1)),
    updatedAt: _fixedNow.subtract(const Duration(days: 1)),
  );
}

ProviderContainer _container({
  required List<CareTask> tasks,
  List<CareCompletion> completions = const [],
}) {
  return ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(includeCare: false),
      careClockProvider.overrideWithValue(() => _fixedNow),
      careTaskRepositoryProvider.overrideWithValue(
        InMemoryCareTaskRepository(tasks),
      ),
      careCompletionRepositoryProvider.overrideWithValue(
        InMemoryCareCompletionRepository(completions),
      ),
      careRecordRepositoryProvider.overrideWithValue(
        InMemoryCareRecordRepository(),
      ),
    ],
  );
}

Future<void> _pumpApp(
  WidgetTester tester, {
  String initialLocation = '/home',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...seededPersistenceOverrides(),
        careClockProvider.overrideWithValue(() => _fixedNow),
      ],
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('当前宠物模式只显示当前宠物任务', () async {
    final container = createSeededPersistenceContainer(
      overrides: [careClockProvider.overrideWithValue(() => _fixedNow)],
    );
    addTearDown(container.dispose);
    await waitForSeededPersistence(container);

    final tasks = container.read(todayCareTasksProvider);

    expect(tasks, isNotEmpty);
    expect(tasks.every((task) => task.petId == 'pet-cat'), isTrue);
  });

  test('全部宠物模式显示多宠物任务', () async {
    final container = createSeededPersistenceContainer(
      overrides: [careClockProvider.overrideWithValue(() => _fixedNow)],
    );
    addTearDown(container.dispose);
    await waitForSeededPersistence(container);

    container.read(careTaskScopeProvider.notifier).showAllPets();
    final petIds = container
        .read(todayCareTasksProvider)
        .map((task) => task.petId)
        .toSet();

    expect(petIds.length, greaterThanOrEqualTo(6));
  });

  test('完成任务后状态更新为 completed', () {
    final container = _container(tasks: [_task()]);
    addTearDown(container.dispose);

    final result = container
        .read(careLoopProvider.notifier)
        .completeTask(taskId: 'task-1');
    final task = container
        .read(careLoopProvider)
        .tasks
        .firstWhere((item) => item.id == 'task-1');

    expect(result.outcome, CareActionOutcome.completed);
    expect(task.status, CareTaskStatus.completed);
    expect(task.resolvedBy, '我');
  });

  test('完成任务后创建一条 CareCompletion', () {
    final container = _container(tasks: [_task()]);
    addTearDown(container.dispose);

    container
        .read(careLoopProvider.notifier)
        .completeTask(taskId: 'task-1', note: '状态正常');
    final completions = container.read(careLoopProvider).completions;

    expect(completions, hasLength(1));
    expect(completions.single.completedBy, '我');
    expect(completions.single.note, '状态正常');
  });

  test('配置生成记录时创建关联 PetRecord', () {
    final container = _container(
      tasks: [_task(recordType: PetRecordType.health)],
    );
    addTearDown(container.dispose);

    container.read(careLoopProvider.notifier).completeTask(taskId: 'task-1');
    final state = container.read(careLoopProvider);

    expect(state.generatedRecords, hasLength(1));
    expect(
      state.completions.single.linkedRecordId,
      state.generatedRecords.single.id,
    );
  });

  test('重复任务只生成一条下一任务', () {
    final container = _container(
      tasks: [_task(repeatRule: const CareRepeatRule.daily())],
    );
    addTearDown(container.dispose);

    final notifier = container.read(careLoopProvider.notifier);
    notifier.completeTask(taskId: 'task-1');
    notifier.completeTask(taskId: 'task-1');
    final tasks = container.read(careLoopProvider).tasks;

    expect(tasks, hasLength(2));
    expect(tasks.where((task) => task.id != 'task-1'), hasLength(1));
  });

  test('单次任务完成后不生成下一任务', () {
    final container = _container(
      tasks: [_task(repeatRule: const CareRepeatRule.once())],
    );
    addTearDown(container.dispose);

    final result = container
        .read(careLoopProvider.notifier)
        .completeTask(taskId: 'task-1');

    expect(result.nextTaskCreated, isFalse);
    expect(container.read(careLoopProvider).tasks, hasLength(1));
  });

  test('连续完成同一任务不会产生重复完成记录', () {
    final container = _container(tasks: [_task()]);
    addTearDown(container.dispose);

    final notifier = container.read(careLoopProvider.notifier);
    notifier.completeTask(taskId: 'task-1');
    final second = notifier.completeTask(taskId: 'task-1');

    expect(second.outcome, CareActionOutcome.alreadyResolved);
    expect(container.read(careLoopProvider).completions, hasLength(1));
  });

  test('30 分钟内重复喂食会显示产品级警告', () {
    final previousTask = _task(
      id: 'feeding-previous',
      type: CareTaskType.feeding,
      status: CareTaskStatus.completed,
      scheduledAt: _fixedNow.subtract(const Duration(minutes: 20)),
    );
    final pendingTask = _task(id: 'feeding-now', type: CareTaskType.feeding);
    final previousCompletion = CareCompletion(
      id: 'completion-previous',
      taskId: previousTask.id,
      petId: previousTask.petId,
      completedBy: '我',
      completedAt: _fixedNow.subtract(const Duration(minutes: 10)),
    );
    final container = _container(
      tasks: [previousTask, pendingTask],
      completions: [previousCompletion],
    );
    addTearDown(container.dispose);

    final result = container
        .read(careLoopProvider.notifier)
        .completeTask(taskId: pendingTask.id);

    expect(result.outcome, CareActionOutcome.duplicateWarning);
    expect(result.warning?.lastCompletion.completedBy, '我');
    expect(container.read(careLoopProvider).completions, hasLength(1));
  });

  test('强制继续重复操作必须填写 overrideReason', () {
    final previousTask = _task(
      id: 'feeding-previous',
      type: CareTaskType.feeding,
      status: CareTaskStatus.completed,
    );
    final pendingTask = _task(id: 'feeding-now', type: CareTaskType.feeding);
    final container = _container(
      tasks: [previousTask, pendingTask],
      completions: [
        CareCompletion(
          id: 'completion-previous',
          taskId: previousTask.id,
          petId: previousTask.petId,
          completedBy: '我',
          completedAt: _fixedNow.subtract(const Duration(minutes: 5)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(careLoopProvider.notifier);
    final missingReason = notifier.completeTask(
      taskId: pendingTask.id,
      force: true,
    );
    final completed = notifier.completeTask(
      taskId: pendingTask.id,
      force: true,
      overrideReason: '确认上一条为少量试吃',
    );

    expect(missingReason.outcome, CareActionOutcome.overrideReasonRequired);
    expect(completed.outcome, CareActionOutcome.completed);
    expect(
      container.read(careLoopProvider).completions.last.overrideReason,
      '确认上一条为少量试吃',
    );
  });

  test('跳过任务保存原因且不创建完成或普通记录', () {
    final container = _container(
      tasks: [
        _task(
          repeatRule: const CareRepeatRule.daily(),
          recordType: PetRecordType.dailyNote,
        ),
      ],
    );
    addTearDown(container.dispose);

    final result = container
        .read(careLoopProvider.notifier)
        .skipTask(taskId: 'task-1', reason: '今日不适用');
    final state = container.read(careLoopProvider);
    final original = state.tasks.firstWhere((task) => task.id == 'task-1');

    expect(result.outcome, CareActionOutcome.skipped);
    expect(original.status, CareTaskStatus.skipped);
    expect(original.skipReason, '今日不适用');
    expect(state.completions, isEmpty);
    expect(state.generatedRecords, isEmpty);
    expect(state.tasks, hasLength(2));
  });

  test('超过 dueAt 的 pending 任务更新为 overdue', () {
    final container = _container(
      tasks: [
        _task(
          scheduledAt: _fixedNow.subtract(const Duration(hours: 2)),
          dueAt: _fixedNow.subtract(const Duration(minutes: 1)),
        ),
      ],
    );
    addTearDown(container.dispose);

    final task = container.read(careLoopProvider).tasks.single;

    expect(task.status, CareTaskStatus.overdue);
  });

  test('六类演示宠物的任务规则不跨物种套用', () {
    final container = createSeededPersistenceContainer(
      overrides: [careClockProvider.overrideWithValue(() => _fixedNow)],
    );
    addTearDown(container.dispose);
    final tasks = container.read(careLoopProvider).tasks;
    Set<CareTaskType> typesFor(String petId) => tasks
        .where((task) => task.petId == petId)
        .map((task) => task.taskType)
        .toSet();

    expect(typesFor('pet-cat'), contains(CareTaskType.deworming));
    expect(typesFor('pet-dog'), contains(CareTaskType.walk));
    expect(typesFor('pet-bird'), contains(CareTaskType.healthObservation));
    expect(typesFor('pet-aquarium'), contains(CareTaskType.waterQuality));
    expect(typesFor('pet-reptile'), contains(CareTaskType.lightingCheck));
    expect(typesFor('pet-small'), contains(CareTaskType.activityObservation));
    expect(typesFor('pet-bird'), isNot(contains(CareTaskType.walk)));
    expect(typesFor('pet-aquarium'), isNot(contains(CareTaskType.deworming)));
    expect(typesFor('pet-reptile'), isNot(contains(CareTaskType.weight)));
  });

  testWidgets('照护历史显示状态、执行人、备注和关联记录', (tester) async {
    await _pumpApp(tester, initialLocation: '/calendar');

    await tester.tap(find.byKey(const Key('open-care-history')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('care-history-page')), findsOneWidget);
    expect(find.text('糯米 · 早餐'), findsOneWidget);
    expect(find.text('执行人：我'), findsWidgets);
    expect(find.text('备注：食欲正常'), findsOneWidget);
    expect(find.text('已生成关联记录'), findsOneWidget);
    expect(find.text('可乐 · 傍晚散步'), findsOneWidget);
    expect(find.text('跳过原因：天气不适合外出'), findsOneWidget);
  });

  testWidgets('320px 下今日照护与完成弹窗无横向溢出', (tester) async {
    await _pumpApp(tester, size: const Size(320, 700));

    expect(find.text('今日照护'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final completeButton = find.byKey(
      const Key('complete-task-care-cat-water'),
    );
    await tester.ensureVisible(completeButton);
    await tester.tap(completeButton);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('complete-care-dialog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('每周指定日期按本地日历生成下一次任务', () {
    final task = _task(
      scheduledAt: DateTime(2026, 7, 26, 8),
      repeatRule: CareRepeatRule.weekly({DateTime.sunday}),
    );

    final next = const CareScheduleService().createNextTask(
      task,
      resolvedAt: DateTime(2026, 7, 26, 10),
    );

    expect(next, isNotNull);
    expect(next!.scheduledAt, DateTime(2026, 8, 2, 8));
    expect(next.scheduledAt.isUtc, isFalse);
  });
}
