import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_record_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_task_repository.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 26, 10);

Future<void> _pumpReminders(
  WidgetTester tester,
  ReminderRepository repository, {
  String initialLocation = '/reminders',
  Size size = const Size(390, 844),
  List<Override> extraOverrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...seededPersistenceOverrides(
          reminderRepository: repository,
          includeCare: extraOverrides.isEmpty,
        ),
        reminderClockProvider.overrideWithValue(() => _fixedNow),
        ...extraOverrides,
      ],
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

class _FailingReminderRepository implements ReminderRepository {
  @override
  bool addIfAbsent(PetReminder reminder) => false;

  @override
  List<PetReminder> getAll() => const [];

  @override
  bool upsert(PetReminder reminder) => false;

  @override
  bool delete(String id) => false;
}

class _ThrowingPersistedCareLoopNotifier extends CareLoopNotifier {
  @override
  CareLoopState build() => CareLoopState(
    tasks: [
      CareTask(
        id: 'persisted-failure-task',
        petId: 'pet-cat',
        title: '持久化失败任务',
        taskType: CareTaskType.custom,
        scheduledAt: _fixedNow,
        status: CareTaskStatus.pending,
        priority: CareTaskPriority.normal,
        sourceReminderId: 'persisted-failure-reminder',
        createdAt: _fixedNow,
        updatedAt: _fixedNow,
      ),
    ],
    completions: const [],
    generatedRecords: const [],
  );

  @override
  Future<CareActionResult> completeTaskPersisted({
    required String taskId,
    String? note,
    bool force = false,
    String? overrideReason,
  }) => Future<CareActionResult>.error(
    StateError('模拟本地持久化写入失败'),
  );
}

Future<void> _openForm(WidgetTester tester) async {
  final button = find.byKey(const Key('new-reminder-button'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _enterAndSave(WidgetTester tester, String title) async {
  await tester.enterText(
    find.byKey(const Key('new-reminder-title-field')),
    title,
  );
  await tester.tap(find.byKey(const Key('save-new-reminder')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('打开新建提醒表单不报错', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);

    await _openForm(tester);

    expect(find.byKey(const Key('new-reminder-dialog')), findsOneWidget);
    expect(find.byKey(const Key('new-reminder-title-field')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('没有可执行关联任务的提醒不会显示假完成操作', (tester) async {
    final reminder = PetReminder(
      id: 'reminder-without-task',
      petId: 'pet-cat',
      title: '没有关联任务',
      dueAt: _fixedNow.add(const Duration(hours: 1)),
    );
    final repository = InMemoryReminderRepository([reminder]);
    await _pumpReminders(
      tester,
      repository,
      extraOverrides: [
        careTaskRepositoryProvider.overrideWithValue(
          InMemoryCareTaskRepository(),
        ),
        careCompletionRepositoryProvider.overrideWithValue(
          InMemoryCareCompletionRepository(),
        ),
        careRecordRepositoryProvider.overrideWithValue(
          InMemoryCareRecordRepository(),
        ),
      ],
    );

    final complete = tester.widget<IconButton>(
      find.byKey(Key('complete-reminder-task-${reminder.id}')),
    );
    expect(complete.onPressed, isNull);
    expect(find.text('暂无可完成的照护任务'), findsOneWidget);

    await tester.tap(
      find.byKey(Key('complete-reminder-task-${reminder.id}')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(repository.getAll(), hasLength(1));
    expect(find.text('已完成关联照护任务'), findsNothing);

    final more = tester.widget<IconButton>(
      find.byKey(Key('reminder-more-${reminder.id}')),
    );
    expect(more.onPressed, isNotNull);
    await tester.tap(find.byKey(Key('reminder-more-${reminder.id}')));
    await tester.pumpAndSettle();
    expect(find.text('编辑提醒'), findsOneWidget);
    expect(find.text('删除提醒'), findsOneWidget);
  });

  testWidgets('重复提醒存在当前待办时仍可完成下一次 occurrence', (tester) async {
    final reminder = PetReminder(
      id: 'repeating-reminder',
      petId: 'pet-cat',
      title: '每日照护',
      dueAt: _fixedNow,
      repeatRule: const CareRepeatRule.daily(),
    );
    final repository = InMemoryReminderRepository([reminder]);
    await _pumpReminders(
      tester,
      repository,
      extraOverrides: [
        careTaskRepositoryProvider.overrideWithValue(
          InMemoryCareTaskRepository([
            CareTask(
              id: 'completed-occurrence',
              petId: reminder.petId,
              title: reminder.title,
              taskType: CareTaskType.custom,
              scheduledAt: _fixedNow.subtract(const Duration(days: 1)),
              status: CareTaskStatus.completed,
              priority: CareTaskPriority.normal,
              sourceReminderId: reminder.id,
              createdAt: _fixedNow,
              updatedAt: _fixedNow,
            ),
            CareTask(
              id: 'pending-occurrence',
              petId: reminder.petId,
              title: reminder.title,
              taskType: CareTaskType.custom,
              scheduledAt: _fixedNow.add(const Duration(days: 1)),
              status: CareTaskStatus.pending,
              priority: CareTaskPriority.normal,
              sourceReminderId: reminder.id,
              createdAt: _fixedNow,
              updatedAt: _fixedNow,
            ),
          ]),
        ),
        careCompletionRepositoryProvider.overrideWithValue(
          InMemoryCareCompletionRepository(),
        ),
        careRecordRepositoryProvider.overrideWithValue(
          InMemoryCareRecordRepository(),
        ),
      ],
    );

    final complete = tester.widget<IconButton>(
      find.byKey(Key('complete-reminder-task-${reminder.id}')),
    );
    expect(complete.onPressed, isNotNull);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
  });

  testWidgets('持久化完成失败会恢复提醒操作并显示真实错误', (tester) async {
    final reminder = PetReminder(
      id: 'persisted-failure-reminder',
      petId: 'pet-cat',
      title: '持久化失败任务',
      dueAt: _fixedNow,
    );
    await _pumpReminders(
      tester,
      InMemoryReminderRepository([reminder]),
      extraOverrides: [
        careLoopProvider.overrideWith(_ThrowingPersistedCareLoopNotifier.new),
      ],
    );

    final button = find.byKey(Key('complete-reminder-task-${reminder.id}'));
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('无法完成对应照护任务，请在“今日照护”中查看状态'), findsOneWidget);
    expect(find.text('已完成关联照护任务'), findsNothing);
    expect(tester.widget<IconButton>(button).onPressed, isNotNull);
  });

  testWidgets('输入标题后保存成功并显示在提醒列表', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);

    await _openForm(tester);
    await _enterAndSave(tester, '检查夜间饮水');

    expect(find.text('检查夜间饮水'), findsOneWidget);
    expect(find.text('已加入当前提醒列表'), findsOneWidget);
  });

  testWidgets('保存后只创建一条提醒', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);

    await _openForm(tester);
    await _enterAndSave(tester, '清洁饮水碗');

    expect(repository.getAll(), hasLength(1));
    expect(repository.getAll().single.title, '清洁饮水碗');
  });

  testWidgets('保存后只关闭弹窗且提醒页面仍在路由栈', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);

    await _openForm(tester);
    await _enterAndSave(tester, '称量体重');

    expect(find.byKey(const Key('new-reminder-dialog')), findsNothing);
    expect(find.byKey(const Key('reminders-page')), findsOneWidget);
    expect(find.byKey(const Key('home-page')), findsNothing);
  });

  testWidgets('保存关闭动画期间没有 controller 生命周期异常', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);
    await _openForm(tester);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '观察活动状态',
    );

    await tester.tap(find.byKey(const Key('save-new-reminder')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('保存完成并 pumpAndSettle 后没有任何 Flutter 异常', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);

    await _openForm(tester);
    await _enterAndSave(tester, '检查环境温度');

    expect(tester.takeException(), isNull);
  });

  testWidgets('连续点击保存不会重复创建提醒', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);
    await _openForm(tester);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '补充日常用品',
    );
    final saveButton = find.byKey(const Key('save-new-reminder'));

    await tester.tap(saveButton);
    await tester.tap(saveButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.getAll(), hasLength(1));
    expect(find.text('补充日常用品'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('保存失败时保留表单并恢复保存按钮', (tester) async {
    await _pumpReminders(tester, _FailingReminderRepository());
    await _openForm(tester);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '失败路径提醒',
    );

    await tester.tap(find.byKey(const Key('save-new-reminder')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('new-reminder-dialog')), findsOneWidget);
    expect(find.text('暂时无法保存，请重试'), findsOneWidget);
    final saveButton = tester.widget<FilledButton>(
      find.byKey(const Key('save-new-reminder')),
    );
    expect(saveButton.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('保存成功返回首页后仍可构建并切换宠物', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository, initialLocation: '/home');
    await tester.tap(find.byKey(const Key('open-reminders')));
    await tester.pumpAndSettle();
    await _openForm(tester);
    await _enterAndSave(tester, '检查饮水');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pet-option-pet-dog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('保存后再次打开表单使用新的 controller 并可继续输入', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);
    await _openForm(tester);
    final firstField = tester.widget<TextFormField>(
      find.byKey(const Key('new-reminder-title-field')),
    );
    await _enterAndSave(tester, '第一次提醒');

    await _openForm(tester);
    final secondField = tester.widget<TextFormField>(
      find.byKey(const Key('new-reminder-title-field')),
    );
    expect(identical(firstField.controller, secondField.controller), isFalse);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '第二次提醒',
    );
    expect(find.text('第二次提醒'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消表单后旧 controller 释放且重新打开不复用', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository);
    await _openForm(tester);
    final firstController = tester
        .widget<TextFormField>(
          find.byKey(const Key('new-reminder-title-field')),
        )
        .controller!;

    await tester.tap(find.byKey(const Key('cancel-new-reminder')));
    await tester.pumpAndSettle();
    expect(repository.getAll(), isEmpty);
    expect(() => firstController.addListener(() {}), throwsFlutterError);

    await _openForm(tester);
    final secondController = tester
        .widget<TextFormField>(
          find.byKey(const Key('new-reminder-title-field')),
        )
        .controller!;
    expect(identical(firstController, secondController), isFalse);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '取消后重新输入',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px 宽度下提醒表单无横向溢出', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pumpReminders(tester, repository, size: const Size(320, 700));

    await _openForm(tester);
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '窄屏提醒',
    );
    await tester.pump();

    expect(find.byKey(const Key('new-reminder-dialog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
