import 'dart:math';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/id_generator.dart';
import 'package:all_pets_journal/core/persistence/local_actor_identity_service.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_completion_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/care_task_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/reminder_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/core/persistence/repositories/app_metadata_repository.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/care/data/drift_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/drift_care_task_repository.dart';
import 'package:all_pets_journal/features/care/presentation/today_care_section.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/care/services/care_schedule_service.dart';
import 'package:all_pets_journal/features/care/services/care_task_action_service.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/records/add_record_page.dart';
import 'package:all_pets_journal/features/records/data/record_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/models/care_completion.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 26, 10);
const _petMapper = PetRowMapper();
const _taskMapper = CareTaskRowMapper();
const _completionMapper = CareCompletionRowMapper();
const _recordMapper = PetRecordRowMapper();
const _reminderMapper = ReminderRowMapper();

class _NoWatchDriftCareTaskRepository extends DriftCareTaskRepository {
  _NoWatchDriftCareTaskRepository(super.database, super.mapper);

  @override
  Stream<List<CareTask>> watchAll() => Stream<List<CareTask>>.empty();
}

class _NoWatchDriftCareCompletionRepository
    extends DriftCareCompletionRepository {
  _NoWatchDriftCareCompletionRepository(super.database, super.mapper);

  @override
  Stream<List<CareCompletion>> watchAll() =>
      Stream<List<CareCompletion>>.empty();
}

class _FailingRecordRepository implements RecordRepository {
  @override
  bool addIfAbsent(PetRecord record) => false;

  @override
  List<PetRecord> getAll() => const [];

  @override
  PetRecord? getById(String id) => null;
}

class _CountingPetRepository extends InMemoryPetRepository {
  _CountingPetRepository(super.seed);

  int updateCalls = 0;

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) {
    updateCalls += 1;
    return super.updatePet(operationId: operationId, pet: pet);
  }
}

ProviderContainer _container({
  RecordRepository? recordRepository,
  ReminderRepository? reminderRepository,
  PetRepository? petRepository,
  RecordDatePicker? datePicker,
  RecordTimePicker? timePicker,
}) {
  return ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(
        petRepository: petRepository,
        recordRepository: recordRepository,
        reminderRepository: reminderRepository,
      ),
      careClockProvider.overrideWithValue(() => _fixedNow),
      recordClockProvider.overrideWithValue(() => _fixedNow),
      reminderClockProvider.overrideWithValue(() => _fixedNow),
      petEditClockProvider.overrideWithValue(() => _fixedNow),
      if (datePicker != null)
        recordDatePickerProvider.overrideWithValue(datePicker),
      if (timePicker != null)
        recordTimePickerProvider.overrideWithValue(timePicker),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
  String initialLocation = '/home',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openCompletion(
  WidgetTester tester, {
  String taskId = 'care-cat-water',
}) async {
  final button = find.byKey(Key('complete-task-$taskId'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

CareTask _persistedCareTask() => CareTask(
  id: 'persisted-failure-task',
  petId: mockPets.first.id,
  title: '持久化失败任务',
  taskType: CareTaskType.feeding,
  scheduledAt: _fixedNow.add(const Duration(hours: 1)),
  dueAt: _fixedNow.add(const Duration(hours: 2)),
  repeatRule: const CareRepeatRule.once(),
  status: CareTaskStatus.pending,
  priority: CareTaskPriority.normal,
  generatedRecordType: PetRecordType.feeding,
  createdAt: _fixedNow,
  updatedAt: _fixedNow,
);

Future<void> _completeWithNote(
  WidgetTester tester,
  String note, {
  bool tapTwice = false,
}) async {
  await _openCompletion(tester);
  await tester.enterText(find.byKey(const Key('care-completion-note')), note);
  final confirm = find.byKey(const Key('confirm-care-completion'));
  await tester.tap(confirm);
  if (tapTwice) {
    await tester.tap(confirm, warnIfMissed: false);
  }
  await tester.pumpAndSettle();
}

Future<void> _openRecordPage(WidgetTester tester) async {
  final action = find.byKey(const Key('quick-action-喂食'));
  await tester.ensureVisible(action);
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> _saveRecord(
  WidgetTester tester, {
  String title = '测试记录',
  String content = '状态稳定',
  bool tapTwice = false,
}) async {
  await tester.enterText(find.byKey(const Key('record-title-field')), title);
  await tester.enterText(
    find.byKey(const Key('record-content-field')),
    content,
  );
  final save = find.byKey(const Key('save-record-button'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  if (tapTwice) {
    await tester.tap(save, warnIfMissed: false);
  }
  await tester.pumpAndSettle();
}

Future<void> _openPetEditor(WidgetTester tester) async {
  final profile = find.byKey(const Key('open-pet-profile'));
  await tester.ensureVisible(profile);
  await tester.tap(profile);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('edit-current-pet-button')));
  await tester.pumpAndSettle();
}

Future<void> _savePetName(
  WidgetTester tester,
  String name, {
  bool tapTwice = false,
}) async {
  await tester.enterText(find.byKey(const Key('edit-pet-name-field')), name);
  final save = find.byKey(const Key('save-edit-pet'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  if (tapTwice) {
    await tester.tap(save, warnIfMissed: false);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('完成任务填写备注后成功提交', (tester) async {
    final container = _container();
    await _pump(tester, container);

    await _completeWithNote(tester, '饮水量正常');

    final task = container
        .read(careLoopProvider)
        .tasks
        .firstWhere((item) => item.id == 'care-cat-water');
    expect(task.status.name, 'completed');
    expect(find.text('已完成任务'), findsOneWidget);
  });

  testWidgets('完成备注写入 CareCompletion', (tester) async {
    final container = _container();
    await _pump(tester, container);

    await _completeWithNote(tester, '已清洗饮水碗');

    final completion = container
        .read(careLoopProvider)
        .completions
        .firstWhere((item) => item.taskId == 'care-cat-water');
    expect(completion.note, '已清洗饮水碗');
    expect(completion.linkedRecordId, isNotNull);
  });

  testWidgets('完成备注在照护历史中显示', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _completeWithNote(tester, '饮水状态良好');

    await tester.tap(find.byKey(const Key('nav-calendar')));
    await tester.pumpAndSettle();
    final history = find.byKey(const Key('open-care-history'));
    await tester.ensureVisible(history);
    await tester.tap(history);
    await tester.pumpAndSettle();

    expect(find.text('备注：饮水状态良好'), findsOneWidget);
  });

  testWidgets('完成弹窗关闭动画结束后无异常', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openCompletion(tester);
    await tester.enterText(
      find.byKey(const Key('care-completion-note')),
      '关闭动画检查',
    );

    await tester.tap(find.byKey(const Key('confirm-care-completion')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('连续确认只创建一条 CareCompletion', (tester) async {
    final container = _container();
    await _pump(tester, container);
    final before = container.read(careLoopProvider).completions.length;

    await _completeWithNote(tester, '快速点击', tapTwice: true);

    expect(container.read(careLoopProvider).completions, hasLength(before + 1));
  });

  testWidgets('完成后首页仍可继续操作', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _completeWithNote(tester, '后续操作检查');

    final switchButton = find.byKey(const Key('pet-switch-button'));
    await tester.ensureVisible(switchButton);
    await tester.tap(switchButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pet-option-pet-dog')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('再次打开完成面板使用新的可用输入框', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openCompletion(tester);
    final firstController = tester
        .widget<TextField>(find.byKey(const Key('care-completion-note')))
        .controller!;
    await tester.enterText(
      find.byKey(const Key('care-completion-note')),
      '第一次',
    );
    await tester.tap(find.byKey(const Key('confirm-care-completion')));
    await tester.pumpAndSettle();

    await _openCompletion(tester, taskId: 'care-cat-litter');
    final secondController = tester
        .widget<TextField>(find.byKey(const Key('care-completion-note')))
        .controller!;
    expect(identical(firstController, secondController), isFalse);
    await tester.enterText(
      find.byKey(const Key('care-completion-note')),
      '第二次仍可输入',
    );
    expect(find.text('第二次仍可输入'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消完成面板后无生命周期异常', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openCompletion(tester);
    final controller = tester
        .widget<TextField>(find.byKey(const Key('care-completion-note')))
        .controller!;

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(() => controller.addListener(() {}), throwsFlutterError);
    expect(tester.takeException(), isNull);
  });

  testWidgets('持久化完成失败后弹窗保持可重试且不显示成功反馈', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.verifyOpen();
    await database
        .into(database.pets)
        .insert(_petMapper.toCompanion(mockPets.first, operationId: 'ui-pet'));
    final task = _persistedCareTask();
    await database
        .into(database.careTasks)
        .insert(_taskMapper.toCompanion(task));
    final failingActionService = CareTaskActionService(
      database: database,
      actor: LocalActorIdentityService(AppMetadataRepository(database)),
      ids: IdGenerator(random: Random(4), clock: () => _fixedNow),
      schedule: const CareScheduleService(),
      taskMapper: _taskMapper,
      completionMapper: _completionMapper,
      recordMapper: _recordMapper,
      reminderMapper: _reminderMapper,
      beforeStage: (_) async => throw Exception('synthetic persisted failure'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          careClockProvider.overrideWithValue(() => _fixedNow),
          currentPetProvider.overrideWithValue(mockPets.first),
          petsProvider.overrideWith((ref) => Stream.value([mockPets.first])),
          todayCareTasksProvider.overrideWithValue([task]),
          careTaskRepositoryProvider.overrideWithValue(
            _NoWatchDriftCareTaskRepository(database, _taskMapper),
          ),
          careCompletionRepositoryProvider.overrideWithValue(
            _NoWatchDriftCareCompletionRepository(database, _completionMapper),
          ),
          careTaskActionServiceProvider.overrideWithValue(failingActionService),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: TodayCareSection()),
          ),
        ),
      ),
    );
    await tester.pump();

    await _openCompletion(tester, taskId: task.id);
    await tester.enterText(
      find.byKey(const Key('care-completion-note')),
      '失败后仍可修改',
    );
    final confirm = find.byKey(const Key('confirm-care-completion'));
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('complete-care-dialog')), findsOneWidget);
    expect(find.text('保存失败，请稍后重试'), findsOneWidget);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    expect(find.byKey(const Key('app-success-feedback')), findsNothing);

    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('complete-care-dialog')), findsOneWidget);
    expect(find.byKey(const Key('app-success-feedback')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump();
  });

  testWidgets('添加记录快速连续点击只保存一条', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openRecordPage(tester);

    await _saveRecord(tester, tapTwice: true);

    expect(container.read(recordListProvider), hasLength(1));
  });

  testWidgets('添加记录成功提示只显示一次', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openRecordPage(tester);

    await _saveRecord(tester, tapTwice: true);

    expect(find.text('本次记录已添加'), findsOneWidget);
  });

  testWidgets('添加记录保存失败不显示成功提示', (tester) async {
    final container = _container(recordRepository: _FailingRecordRepository());
    await _pump(tester, container, initialLocation: '/records/add');

    await _saveRecord(tester);

    expect(find.byKey(const Key('add-record-page')), findsOneWidget);
    expect(find.text('保存失败，请稍后重试'), findsOneWidget);
    expect(find.text('本次记录已添加'), findsNothing);
  });

  testWidgets('新建提醒快速点击只创建一条且提示一次', (tester) async {
    final repository = InMemoryReminderRepository();
    final container = _container(reminderRepository: repository);
    await _pump(tester, container, initialLocation: '/reminders');
    final newReminder = find.byKey(const Key('new-reminder-button'));
    await tester.ensureVisible(newReminder);
    await tester.tap(newReminder);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '快速提醒',
    );
    final save = find.byKey(const Key('save-new-reminder'));

    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.getAll(), hasLength(1));
    expect(find.text('已加入当前提醒列表'), findsOneWidget);
  });

  testWidgets('编辑宠物快速点击只更新一次', (tester) async {
    final repository = _CountingPetRepository(mockPets);
    final container = _container(petRepository: repository);
    await _pump(tester, container);
    await _openPetEditor(tester);

    await _savePetName(tester, '糯米更新', tapTwice: true);

    expect(repository.updateCalls, 1);
  });

  testWidgets('点击发生时间可打开日期选择器', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.text('取消'), findsWidgets);
    expect(find.text('确定'), findsOneWidget);
  });

  testWidgets('选择日期和时间后正确显示', (tester) async {
    final selected = DateTime(2026, 7, 24, 20, 30);
    final container = _container(
      datePicker: (context, initialDate, lastDate) async => selected,
      timePicker: (context, initialTime) async =>
          const TimeOfDay(hour: 20, minute: 30),
    );
    await _pump(tester, container, initialLocation: '/records/add');

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(find.text('7月24日 20:30'), findsOneWidget);
  });

  testWidgets('保存记录使用用户选择的完整发生时间', (tester) async {
    final selected = DateTime(2026, 7, 24, 20, 30);
    final container = _container(
      datePicker: (context, initialDate, lastDate) async => selected,
      timePicker: (context, initialTime) async =>
          const TimeOfDay(hour: 20, minute: 30),
    );
    await _pump(tester, container, initialLocation: '/records/add');
    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    await _saveRecord(tester);

    expect(container.read(recordListProvider).single.occurredAt, selected);
  });

  testWidgets('取消时间选择不修改原发生时间', (tester) async {
    final container = _container(
      datePicker: (context, initialDate, lastDate) async =>
          DateTime(2026, 7, 24),
      timePicker: (context, initialTime) async => null,
    );
    await _pump(tester, container, initialLocation: '/records/add');
    final original = find.text('7月26日（今天）10:00');
    expect(original, findsOneWidget);

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(original, findsOneWidget);
  });

  testWidgets('未来发生时间不能确认或保存', (tester) async {
    final container = _container(
      datePicker: (context, initialDate, lastDate) async =>
          DateTime(2026, 7, 26),
      timePicker: (context, initialTime) async =>
          const TimeOfDay(hour: 10, minute: 30),
    );
    await _pump(tester, container, initialLocation: '/records/add');

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(find.text('发生时间不能晚于当前时间'), findsOneWidget);
    expect(find.text('7月26日（今天）10:00'), findsOneWidget);
    expect(container.read(recordListProvider), isEmpty);
  });

  test('今天、昨天、同年和跨年发生时间格式正确', () {
    final now = DateTime(2026, 7, 26, 16);

    expect(
      formatRecordOccurredAt(DateTime(2026, 7, 26, 16), now),
      '7月26日（今天）16:00',
    );
    expect(
      formatRecordOccurredAt(DateTime(2026, 7, 25, 20, 30), now),
      '7月25日（昨天）20:30',
    );
    expect(
      formatRecordOccurredAt(DateTime(2026, 7, 24, 20, 30), now),
      '7月24日 20:30',
    );
    expect(
      formatRecordOccurredAt(DateTime(2025, 7, 24, 20, 30), now),
      '2025年7月24日 20:30',
    );
  });

  testWidgets('320px 下发生时间与选择器无横向溢出', (tester) async {
    final container = _container();
    await _pump(
      tester,
      container,
      initialLocation: '/records/add',
      size: const Size(320, 700),
    );

    await tester.ensureVisible(find.byKey(const Key('record-occurred-at')));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('档案铅笔进入编辑页而不是添加页', (tester) async {
    final container = _container();
    await _pump(tester, container);

    await _openPetEditor(tester);

    expect(find.byKey(const Key('edit-pet-page')), findsOneWidget);
    expect(find.byKey(const Key('add-pet-page')), findsNothing);
    expect(find.text('编辑宠物档案'), findsOneWidget);
  });

  testWidgets('编辑页正确预填当前宠物资料', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openPetEditor(tester);

    final name = tester.widget<TextFormField>(
      find.byKey(const Key('edit-pet-name-field')),
    );
    final breed = tester.widget<TextFormField>(
      find.byKey(const Key('edit-pet-breed-field')),
    );
    final metric = tester.widget<TextFormField>(
      find.byKey(const Key('edit-pet-metric-field')),
    );
    expect(name.controller?.text, '糯米');
    expect(breed.controller?.text, '英短蓝猫');
    expect(metric.controller?.text, '4.8 kg');
    expect(find.text('2022年6月1日'), findsOneWidget);
  });

  testWidgets('编辑页不会把待记录体重展示文案写入输入框', (tester) async {
    final pets = [
      mockPets.first.copyWith(currentMetric: '待记录体重', clearWeight: true),
    ];
    final container = _container(petRepository: InMemoryPetRepository(pets));
    await _pump(tester, container);
    await _openPetEditor(tester);

    final metric = tester.widget<TextFormField>(
      find.byKey(const Key('edit-pet-metric-field')),
    );
    expect(metric.controller?.text, isEmpty);
  });

  testWidgets('保存编辑后更新同一 petId', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openPetEditor(tester);

    await _savePetName(tester, '糯米新名');

    final updated = container
        .read(petsProvider)
        .value!
        .firstWhere((pet) => pet.id == 'pet-cat');
    expect(updated.id, 'pet-cat');
    expect(updated.name, '糯米新名');
    expect(container.read(currentPetIdProvider), 'pet-cat');
  });

  testWidgets('保存编辑后宠物总数不增加', (tester) async {
    final container = _container();
    await _pump(tester, container);
    final before = container.read(petsProvider).value!.length;
    await _openPetEditor(tester);

    await _savePetName(tester, '糯米档案');

    expect(container.read(petsProvider).value, hasLength(before));
  });

  testWidgets('取消编辑不修改原宠物数据', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openPetEditor(tester);
    await tester.enterText(
      find.byKey(const Key('edit-pet-name-field')),
      '不应保存',
    );

    await tester.tap(find.byKey(const Key('cancel-edit-pet')));
    await tester.pumpAndSettle();

    expect(container.read(currentPetProvider)?.name, '糯米');
    expect(find.byKey(const Key('pet-profile-page')), findsOneWidget);
  });

  testWidgets('修改后详情页立即显示新数据', (tester) async {
    final container = _container();
    await _pump(tester, container);
    await _openPetEditor(tester);

    await _savePetName(tester, '糯米即时更新');

    expect(find.byKey(const Key('pet-profile-page')), findsOneWidget);
    expect(find.text('糯米即时更新'), findsOneWidget);
    expect(find.text('已保存宠物资料'), findsOneWidget);
  });

  testWidgets('现有添加宠物和品种选择流程不受影响', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/add?species=cat');

    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pet-breed-field')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pet-breed-selector-page')), findsOneWidget);
    expect(find.text('选择猫咪品种'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
