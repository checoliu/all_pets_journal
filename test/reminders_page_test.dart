import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 26, 10);

Future<void> _pumpReminders(
  WidgetTester tester,
  ReminderRepository repository, {
  String initialLocation = '/reminders',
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
        reminderRepositoryProvider.overrideWithValue(repository),
        reminderClockProvider.overrideWithValue(() => _fixedNow),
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
