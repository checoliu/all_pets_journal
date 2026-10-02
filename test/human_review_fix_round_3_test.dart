import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/core/theme/app_theme.dart';
import 'package:all_pets_journal/core/widgets/app_destructive_confirmation.dart';
import 'package:all_pets_journal/core/widgets/app_time_picker.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_task_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_completion_repository.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft_review_page.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/care_completion.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _now = DateTime(2026, 7, 26, 10);

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required String location,
  Size size = const Size(390, 844),
  double textScale = 1,
  InMemoryReminderRepository? reminderRepository,
  Widget? page,
  bool includeCare = true,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final database = AppDatabase(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(
        reminderRepository: reminderRepository,
        includeCare: includeCare,
      ),
      appDatabaseProvider.overrideWithValue(database),
      careClockProvider.overrideWithValue(() => _now),
      reminderClockProvider.overrideWithValue(() => _now),
      ...overrides,
    ],
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await database.close();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: page == null
          ? AllPetsJournalApp(initialLocation: location)
          : MaterialApp(theme: AppTheme.light, home: page),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> _expectExternalField(
  WidgetTester tester,
  String key,
  String label,
) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  final field = target.evaluate().single.widget is TextField
      ? target
      : find.descendant(of: target, matching: find.byType(TextField));
  expect(field, findsOneWidget);
  expect(tester.widget<TextField>(field).decoration?.labelText, isNull);
  final externalLabel = find.text(label).last;
  expect(externalLabel, findsOneWidget);
  expect(
    tester.getBottomLeft(externalLabel).dy,
    lessThanOrEqualTo(tester.getTopLeft(field).dy),
    reason: '$label must sit above its input border',
  );
  expect(
    tester.getTopLeft(externalLabel).dx,
    closeTo(tester.getTopLeft(field).dx, 1),
  );
}

Future<void> _openNewReminder(WidgetTester tester) async {
  final button = find.byKey(const Key('new-reminder-button'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('添加宠物的标题、品种、体重和备注均在边框上方', (tester) async {
    await _pump(tester, location: '/pets/add?species=cat');
    for (final entry in {
      'pet-name-field': '名字 *',
      'pet-breed-field': '猫咪品种 *',
      'pet-metric-field': '当前体重',
      'pet-notes-field': '备注（选填）',
    }.entries) {
      await _expectExternalField(tester, entry.key, entry.value);
    }
  });

  testWidgets('物种专属选择与自由输入不使用描边浮动标题', (tester) async {
    await _pump(tester, location: '/pets/add?species=aquatic');
    await _expectExternalField(tester, 'pet-detail-field-缸体体积', '缸体体积');
    final choice = find.byKey(const Key('pet-detail-choice-水体类型'));
    await tester.ensureVisible(choice);
    await tester.pumpAndSettle();
    final input = find.descendant(
      of: choice,
      matching: find.byType(InputDecorator),
    );
    expect(tester.widget<InputDecorator>(input).decoration.labelText, isNull);
    expect(find.text('水体类型'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('水体类型')).dy,
      lessThanOrEqualTo(tester.getTopLeft(input).dy),
    );
  });

  testWidgets('编辑宠物预填值与外置标题同时保留', (tester) async {
    await _pump(tester, location: '/pets/pet-cat/edit');
    for (final entry in {
      'edit-pet-name-field': '名称 *',
      'edit-pet-species-field': '宠物大类',
      'edit-pet-breed-field': '猫咪品种 *',
      'edit-pet-metric-field': '当前体重',
      'edit-pet-notes-field': '备注（选填）',
    }.entries) {
      await _expectExternalField(tester, entry.key, entry.value);
    }
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('edit-pet-name-field')))
          .controller
          ?.text,
      mockPets.first.name,
    );
  });

  testWidgets('记录标题和正文使用外置标题并保留不同输入高度', (tester) async {
    await _pump(tester, location: '/records/add');
    await _expectExternalField(tester, 'record-title-field', '标题 *');
    await _expectExternalField(tester, 'record-content-field', '详细内容（选填）');
    expect(
      tester.getSize(find.byKey(const Key('record-content-field'))).height,
      greaterThan(
        tester.getSize(find.byKey(const Key('record-title-field'))).height,
      ),
    );
  });

  testWidgets('自定义记录类型标题外置且 20 字限制不变', (tester) async {
    await _pump(tester, location: '/records/add?type=自定义');
    await _expectExternalField(tester, 'custom-record-type-field', '自定义类型名称 *');
    final field = find.byKey(const Key('custom-record-type-field'));
    await tester.enterText(field, '字' * 21);
    expect(
      tester.widget<TextFormField>(field).controller?.text.characters.length,
      20,
    );
  });

  testWidgets('称重记录数值标题外置且单位选择仍独立', (tester) async {
    await _pump(tester, location: '/records/add?type=体重');
    await _expectExternalField(tester, 'weight-value-field', '重量数值 *');
    expect(find.byKey(const Key('record-weight-unit-choice')), findsOneWidget);
  });

  testWidgets('新建提醒名称外置、校验及 60 字保存行为不变', (tester) async {
    final repository = InMemoryReminderRepository();
    await _pump(tester, location: '/reminders', reminderRepository: repository);
    await _openNewReminder(tester);
    await _expectExternalField(tester, 'new-reminder-title-field', '提醒名称');
    final field = find.byKey(const Key('new-reminder-title-field'));
    expect(tester.widget<TextFormField>(field).controller?.text, isEmpty);
    await tester.tap(find.byKey(const Key('save-new-reminder')));
    await tester.pumpAndSettle();
    expect(find.text('请输入提醒名称'), findsOneWidget);
    expect(repository.getAll(), isEmpty);
    await tester.enterText(field, '字' * 61);
    expect(
      tester.widget<TextFormField>(field).controller?.text.characters.length,
      60,
    );
    await tester.tap(find.byKey(const Key('save-new-reminder')));
    await tester.pumpAndSettle();
    expect(repository.getAll(), hasLength(1));
    expect(repository.getAll().single.title, '字' * 60);
    expect(tester.takeException(), isNull);
  });

  testWidgets('编辑提醒外置标题不改变原 id 或取消行为', (tester) async {
    final repository = InMemoryReminderRepository(mockReminders);
    await _pump(tester, location: '/reminders', reminderRepository: repository);
    final more = find.byKey(const Key('reminder-more-reminder-cat-1'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-choice-option-edit')));
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'edit-reminder-title-field', '提醒名称');
    await tester.enterText(
      find.byKey(const Key('edit-reminder-title-field')),
      '不保存的改动',
    );
    await tester.tap(find.byKey(const Key('cancel-new-reminder')));
    await tester.pumpAndSettle();
    expect(
      repository
          .getAll()
          .firstWhere((item) => item.id == 'reminder-cat-1')
          .title,
      '清洗饮水机',
    );
  });

  testWidgets('反馈正文外置标题且必填和 120 字计数仍正确', (tester) async {
    await _pump(tester, location: '/help-feedback');
    await _expectExternalField(tester, 'feedback-content-field', '反馈内容 *');
    final field = find.byKey(const Key('feedback-content-field'));
    await tester.enterText(field, '字' * 121);
    await tester.pump();
    expect(
      tester.widget<TextFormField>(field).controller?.text.characters.length,
      120,
    );
    expect(find.text('120/120'), findsOneWidget);
  });

  testWidgets('品种搜索与自定义名称不会切开输入框边线', (tester) async {
    await _pump(tester, location: '/pets/breeds?species=cat');
    await _expectExternalField(tester, 'breed-search-field', '搜索猫咪品种');
    final custom = find.byKey(const Key('breed-option-cat-special-custom'));
    for (
      var attempt = 0;
      attempt < 15 && custom.evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(
        find.byKey(const Key('breed-options-list')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(custom);
    await tester.tap(custom);
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'custom-breed-field', '自定义名称');
  });

  testWidgets('跳过原因外置标题且仍要求原因', (tester) async {
    await _pump(tester, location: '/home');
    final more = find.byKey(const Key('task-menu-care-cat-water'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-choice-option-skip')));
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'care-skip-reason', '跳过原因（必填）');
    await tester.tap(find.byKey(const Key('confirm-care-skip')));
    await tester.pumpAndSettle();
    expect(find.text('请选择或填写跳过原因'), findsOneWidget);
  });

  testWidgets('删除确认短句使用外置标题且取消不会确认', (tester) async {
    bool? confirmed;
    await _pump(
      tester,
      location: '/home',
      page: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              confirmed = await showAppDestructiveConfirmation(
                context: context,
                title: '测试确认',
                description: '仅检查表单',
                confirmationPhrase: '确认',
                actionLabel: '确认操作',
              );
            },
            child: const Text('打开'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('destructive-confirm-continue')));
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'destructive-confirm-field', '确认短句');
    await tester.tap(find.byKey(const Key('destructive-confirm-cancel')));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
  });

  testWidgets('资料候选检查字段使用外置标题且不伪造正式保存', (tester) async {
    await _pump(
      tester,
      location: '/home',
      page: PetProfileDraftReviewPage(
        draft: PetProfileDraft(
          id: 'test-draft',
          status: PetProfileDraftStatus.unavailable,
          createdAt: _now,
        ),
      ),
    );
    await _expectExternalField(tester, 'draft-name-field', '名字');
    await _expectExternalField(tester, 'draft-breed-field', '可能品种');
    expect(tester.takeException(), isNull);
  });

  testWidgets('手动时间的格式说明外置且确认值不变', (tester) async {
    TimeOfDay? selected;
    await _pump(
      tester,
      location: '/home',
      page: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              selected = await showAppTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 8, minute: 30),
                title: '选择时间',
              );
            },
            child: const Text('打开'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-time-manual-toggle')));
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'app-time-manual-field', '24 小时制时间');
    await tester.enterText(
      find.byKey(const Key('app-time-manual-field')),
      '16:45',
    );
    await tester.tap(find.byKey(const Key('app-time-picker-confirm')));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 16, minute: 45));
  });

  testWidgets('重复操作原因标题外置且空原因仍不能继续', (tester) async {
    CareTask task(String id, CareTaskStatus status) => CareTask(
      id: id,
      petId: 'pet-cat',
      title: '喂食',
      taskType: CareTaskType.feeding,
      scheduledAt: _now,
      status: status,
      priority: CareTaskPriority.normal,
      createdAt: _now,
      updatedAt: _now,
    );
    await _pump(
      tester,
      location: '/home',
      includeCare: false,
      overrides: [
        careTaskRepositoryProvider.overrideWithValue(
          InMemoryCareTaskRepository([
            task('previous-feed', CareTaskStatus.completed),
            task('pending-feed', CareTaskStatus.pending),
          ]),
        ),
        careCompletionRepositoryProvider.overrideWithValue(
          InMemoryCareCompletionRepository([
            CareCompletion(
              id: 'previous-completion',
              taskId: 'previous-feed',
              petId: 'pet-cat',
              completedBy: '我',
              completedAt: _now.subtract(const Duration(minutes: 10)),
            ),
          ]),
        ),
      ],
    );
    final complete = find.byKey(const Key('complete-task-pending-feed'));
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-care-completion')));
    await tester.pumpAndSettle();
    await _expectExternalField(tester, 'care-override-reason', '继续原因（必填）');
    await tester.tap(find.byKey(const Key('confirm-care-override')));
    await tester.pumpAndSettle();
    expect(find.text('请填写继续操作的原因'), findsOneWidget);
  });

  testWidgets('200% 文字的完成备注可显示两行且计数不挤入输入容器', (tester) async {
    await _pump(tester, location: '/home', textScale: 2);
    final complete = find.byKey(const Key('complete-task-care-cat-water'));
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();
    final note = find.byKey(const Key('care-completion-note'));
    await tester.enterText(note, '第一行\n第二行');
    await tester.pumpAndSettle();
    final editable = find.descendant(
      of: note,
      matching: find.byType(EditableText),
    );
    expect(tester.getSize(editable).height, greaterThanOrEqualTo(80));
    expect(tester.takeException(), isNull);
  });

  for (final action in ['complete', 'skip']) {
    testWidgets('$action 照护表单 200% 文字键盘下仍能输入并取消', (tester) async {
      await _pump(tester, location: '/home', textScale: 2);
      final button = find.byKey(
        Key(
          action == 'complete'
              ? 'complete-task-care-cat-water'
              : 'task-menu-care-cat-water',
        ),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      if (action == 'skip') {
        await tester.tap(find.byKey(const Key('app-choice-option-skip')));
        await tester.pumpAndSettle();
      }
      final field = find.byKey(
        Key(action == 'complete' ? 'care-completion-note' : 'care-skip-reason'),
      );
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.enterText(field, '第一行\n第二行');
      await tester.pumpAndSettle();
      final confirm = find.byKey(
        Key(
          action == 'complete'
              ? 'confirm-care-completion'
              : 'confirm-care-skip',
        ),
      );
      expect(confirm.hitTestable(), findsOneWidget);
      expect(tester.getBottomRight(confirm).dy, lessThanOrEqualTo(544));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('取消').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('提醒输入容器高度紧凑且外置标题保留无障碍名称', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pump(tester, location: '/reminders');
      await _openNewReminder(tester);
      final field = find.byKey(const Key('new-reminder-title-field'));
      final editable = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      final box = InputDecorator.containerOf(tester.element(editable))!;
      expect(box.size.height, inInclusiveRange(52, 60));
      expect(find.bySemanticsLabel(RegExp('提醒名称')), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  for (final config in [(320.0, 1.0), (390.0, 1.3), (430.0, 2.0)]) {
    testWidgets('提醒 ${config.$1}px / ${config.$2}x 键盘下标签及操作可达', (tester) async {
      await _pump(
        tester,
        location: '/reminders',
        size: Size(config.$1, 844),
        textScale: config.$2,
      );
      await _openNewReminder(tester);
      final field = find.byKey(const Key('new-reminder-title-field'));
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await _expectExternalField(tester, 'new-reminder-title-field', '提醒名称');
      final save = find.byKey(const Key('save-new-reminder'));
      expect(tester.getBottomRight(save).dy, lessThanOrEqualTo(544));
      expect(tester.getBottomRight(save).dx, lessThanOrEqualTo(config.$1));
      await tester.enterText(field, '检查饮水');
      await tester.tap(find.byKey(const Key('cancel-new-reminder')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final config in [
    ('/pets/add?species=cat', 'pet-name-field', 'save-pet-button'),
    ('/pets/pet-cat/edit', 'edit-pet-name-field', 'save-edit-pet'),
    ('/records/add', 'record-title-field', 'save-record-button'),
    ('/help-feedback', 'feedback-content-field', 'submit-feedback-button'),
  ]) {
    testWidgets('${config.$1} 200% 文字键盘下仍能滚动至底部操作', (tester) async {
      await _pump(tester, location: config.$1, textScale: 2);
      final field = find.byKey(Key(config.$2));
      await tester.ensureVisible(field);
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      final action = find.byKey(Key(config.$3));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(action).dy, lessThanOrEqualTo(544));
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
