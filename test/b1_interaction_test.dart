import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/theme/app_colors.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/records/add_record_page.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 27, 10);

class _MutableReminderRepository implements ReminderRepository {
  _MutableReminderRepository(Iterable<PetReminder> seed)
    : _items = {for (final item in seed) item.id: item};

  final Map<String, PetReminder> _items;
  int upsertCalls = 0;
  bool failUpsert = false;

  @override
  bool addIfAbsent(PetReminder reminder) {
    if (_items.containsKey(reminder.id)) {
      return false;
    }
    _items[reminder.id] = reminder;
    return true;
  }

  @override
  bool delete(String id) => _items.remove(id) != null;

  @override
  List<PetReminder> getAll() => List.unmodifiable(_items.values);

  @override
  bool upsert(PetReminder reminder) {
    upsertCalls += 1;
    if (failUpsert || !_items.containsKey(reminder.id)) {
      return false;
    }
    _items[reminder.id] = reminder;
    return true;
  }
}

class _CountingPetRepository extends InMemoryPetRepository {
  _CountingPetRepository(super.seed);

  int addCalls = 0;

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) {
    addCalls += 1;
    return super.createPet(operationId: operationId, pet: pet);
  }
}

ProviderContainer _container({
  ReminderRepository? reminderRepository,
  PetRepository? petRepository,
}) {
  return ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(
        petRepository: petRepository,
        reminderRepository: reminderRepository,
      ),
      careClockProvider.overrideWithValue(() => _fixedNow),
      recordClockProvider.overrideWithValue(() => _fixedNow),
      reminderClockProvider.overrideWithValue(() => _fixedNow),
      petEditClockProvider.overrideWithValue(() => _fixedNow),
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

Future<void> _chooseCustomRecordType(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('record-type-choice')));
  await tester.pumpAndSettle();
  final option = find.byKey(
    Key('app-choice-option-${Uri.encodeComponent('自定义')}'),
  );
  for (var attempt = 0; attempt < 8 && option.evaluate().isEmpty; attempt++) {
    await tester.drag(
      find.byKey(const Key('app-choice-options')),
      const Offset(0, -160),
    );
    await tester.pump();
  }
  await tester.tap(option);
  await tester.pumpAndSettle();
}

Future<void> _openReminderActions(
  WidgetTester tester,
  String reminderId,
) async {
  final button = find.byKey(Key('reminder-more-$reminderId'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _prepareCatPetForm(
  WidgetTester tester, {
  required String name,
}) async {
  await tester.tap(find.byKey(const Key('species-cat')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('pet-name-field')), name);
  await tester.tap(find.byKey(const Key('pet-breed-field')));
  await tester.pumpAndSettle();
  final breed = find.byKey(const Key('breed-option-cat-british-shorthair'));
  await tester.ensureVisible(breed);
  await tester.tap(breed);
  await tester.pumpAndSettle();
}

Future<void> _savePet(WidgetTester tester, {bool tapTwice = false}) async {
  final save = find.byKey(const Key('save-pet-button'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  if (tapTwice) {
    await tester.tap(save, warnIfMissed: false);
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('选择自定义记录类型后出现输入框', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');

    await _chooseCustomRecordType(tester);

    expect(find.byKey(const Key('custom-record-type-field')), findsOneWidget);
    expect(find.text('自定义类型名称 *'), findsOneWidget);
  });

  testWidgets('纯空白自定义记录类型不能保存', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    await tester.enterText(
      find.byKey(const Key('custom-record-type-field')),
      '   ',
    );
    await tester.enterText(find.byKey(const Key('record-title-field')), '护理记录');

    final save = find.byKey(const Key('save-record-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('请填写自定义类型名称'), findsOneWidget);
    expect(container.read(recordListProvider), isEmpty);
  });

  testWidgets('超过20个字符的自定义类型被阻止', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    await tester.enterText(
      find.byKey(const Key('custom-record-type-field')),
      '这是一个明显超过二十个字符长度限制的自定义类型名称',
    );

    final field = tester.widget<TextFormField>(
      find.byKey(const Key('custom-record-type-field')),
    );
    expect(field.controller?.text.characters.length, 20);
  });

  testWidgets('保存后列表优先显示自定义类型名称', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    await tester.enterText(
      find.byKey(const Key('custom-record-type-field')),
      '  剪指甲  ',
    );
    await tester.enterText(find.byKey(const Key('record-title-field')), '完成护理');
    final save = find.byKey(const Key('save-record-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final record = container.read(recordListProvider).single;
    expect(record.type, PetRecordType.custom);
    expect(record.customTypeName, '剪指甲');
    expect(record.displayTypeLabel, '剪指甲');
    await tester.tap(find.byKey(const Key('open-pet-profile')));
    await tester.pumpAndSettle();
    expect(find.textContaining('· 剪指甲'), findsOneWidget);
    expect(find.textContaining('· 自定义'), findsNothing);
  });

  testWidgets('切换回预设类型后隐藏并清空自定义值', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    await tester.enterText(
      find.byKey(const Key('custom-record-type-field')),
      '梳毛',
    );
    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(Key('app-choice-option-${Uri.encodeComponent('日常')}')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('custom-record-type-field')), findsNothing);

    await _chooseCustomRecordType(tester);
    final field = tester.widget<TextFormField>(
      find.byKey(const Key('custom-record-type-field')),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('自定义记录快速保存只创建一条', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    await tester.enterText(
      find.byKey(const Key('custom-record-type-field')),
      '洗澡',
    );
    await tester.enterText(find.byKey(const Key('record-title-field')), '洗澡完成');
    final save = find.byKey(const Key('save-record-button'));
    await tester.ensureVisible(save);

    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(container.read(recordListProvider), hasLength(1));
  });

  testWidgets('记录页关闭后自定义输入控制器正常释放', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await _chooseCustomRecordType(tester);
    final controller = tester
        .widget<TextFormField>(
          find.byKey(const Key('custom-record-type-field')),
        )
        .controller!;

    await tester.tap(find.text('取消').first);
    await tester.pumpAndSettle();

    expect(() => controller.addListener(() {}), throwsFlutterError);
    expect(tester.takeException(), isNull);
  });

  testWidgets('我的页面不再显示时区设置', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/profile');

    expect(find.text('时区'), findsNothing);
    expect(find.textContaining('Asia/Shanghai'), findsNothing);
  });

  test('统一时钟返回设备本地时间', () {
    final container = _container();
    addTearDown(container.dispose);

    expect(container.read(recordClockProvider)().isUtc, isFalse);
    expect(container.read(reminderClockProvider)().isUtc, isFalse);
    expect(container.read(careClockProvider)().isUtc, isFalse);
  });

  test('今天昨天和跨年格式继续正确', () {
    final now = DateTime(2026, 7, 27, 16);
    expect(
      formatRecordOccurredAt(DateTime(2026, 7, 27, 9), now),
      '7月27日（今天）09:00',
    );
    expect(
      formatRecordOccurredAt(DateTime(2026, 7, 26, 9), now),
      '7月26日（昨天）09:00',
    );
    expect(
      formatRecordOccurredAt(DateTime(2025, 7, 26, 9), now),
      '2025年7月26日 09:00',
    );
  });

  testWidgets('提醒卡片显示更多操作且不显示装饰铃铛', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');

    expect(
      find.byKey(const Key('reminder-more-reminder-cat-1')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.notifications_none_rounded), findsNothing);
  });

  test('置顶提醒排序到重要和普通提醒之前', () async {
    final repository = InMemoryReminderRepository(mockReminders);
    final container = _container(reminderRepository: repository);
    addTearDown(container.dispose);
    await waitForSeededPersistence(container);

    await container
        .read(reminderListProvider.notifier)
        .togglePinned('reminder-cat-2');
    final reminders = container.read(currentPetRemindersProvider);

    expect(reminders.first.id, 'reminder-cat-2');
  });

  testWidgets('标为重要后显示橙色标记', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    await _openReminderActions(tester, 'reminder-cat-1');

    await tester.tap(find.byKey(const Key('app-choice-option-important')));
    await tester.pumpAndSettle();

    expect(find.text('重要'), findsOneWidget);
    expect(find.byKey(const Key('reminder-pinned-indicator')), findsNothing);
  });

  testWidgets('编辑提醒更新原 id 且不新增', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    final before = container.read(reminderListProvider).length;
    await _openReminderActions(tester, 'reminder-cat-1');
    await tester.tap(find.byKey(const Key('app-choice-option-edit')));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('edit-reminder-title-field'));
    expect(tester.widget<TextFormField>(field).controller?.text, '清洗饮水机');
    await tester.enterText(field, '清洗并检查饮水机');
    await tester.tap(find.byKey(const Key('save-edit-reminder')));
    await tester.pumpAndSettle();

    final reminders = container.read(reminderListProvider);
    expect(reminders, hasLength(before));
    expect(
      reminders.firstWhere((item) => item.id == 'reminder-cat-1').title,
      '清洗并检查饮水机',
    );
  });

  testWidgets('确认删除提醒后数量减少', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    final before = container.read(reminderListProvider).length;
    await _openReminderActions(tester, 'reminder-cat-1');
    await tester.tap(find.byKey(const Key('app-choice-option-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-reminder')));
    await tester.pumpAndSettle();

    expect(container.read(reminderListProvider), hasLength(before - 1));
    expect(find.text('清洗饮水机'), findsNothing);
  });

  testWidgets('提醒页右上角不再存在重复新建入口', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');

    expect(find.byKey(const Key('new-reminder-action')), findsNothing);
    expect(find.byKey(const Key('new-reminder-button')), findsOneWidget);
  });

  testWidgets('全部宠物页面只有底部一个添加入口', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/manage');

    expect(find.byKey(const Key('all-pets-add-button')), findsOneWidget);
    expect(find.byTooltip('添加宠物'), findsNothing);
    expect(find.bySemanticsLabel('添加新宠物'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('全部宠物底部添加按钮位于 SafeArea', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/manage');

    expect(find.byKey(const Key('all-pets-add-safe-area')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('all-pets-add-button')),
        matching: find.byType(SafeArea),
      ),
      findsOneWidget,
    );
  });

  testWidgets('从全部宠物添加后返回列表且数量增加', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/manage');
    final before = container.read(petsProvider).value!.length;
    await tester.tap(find.byKey(const Key('all-pets-add-button')));
    await tester.pumpAndSettle();
    await _prepareCatPetForm(tester, name: '新伙伴');

    await _savePet(tester);

    expect(find.byKey(const Key('all-pets-page')), findsOneWidget);
    expect(find.text('新伙伴'), findsOneWidget);
    expect(container.read(petsProvider).value, hasLength(before + 1));
    expect(container.read(currentPetIdProvider), 'pet-cat');
  });

  testWidgets('从切换宠物添加后新宠物成为当前宠物', (tester) async {
    final container = _container(
      petRepository: InMemoryPetRepository([mockPets.first]),
    );
    await _pump(tester, container);
    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    final add = find.byKey(const Key('switcher-add-pet-button'));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await _prepareCatPetForm(tester, name: '当前新宠');

    await _savePet(tester);

    final created = container.read(currentPetProvider);
    expect(created?.name, '当前新宠');
    expect(find.text('切换当前宠物'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('pet-switcher-list-viewport')),
        matching: find.byKey(Key('pet-option-${created!.id}')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('快速双击添加宠物只新增一只', (tester) async {
    final repository = _CountingPetRepository(mockPets);
    final container = _container(petRepository: repository);
    await _pump(tester, container, initialLocation: '/pets/manage');
    final before = container.read(petsProvider).value!.length;
    await tester.tap(find.byKey(const Key('all-pets-add-button')));
    await tester.pumpAndSettle();
    await _prepareCatPetForm(tester, name: '只加一次');

    await _savePet(tester, tapTwice: true);

    expect(container.read(petsProvider).value, hasLength(before + 1));
    expect(repository.addCalls, 1);
  });

  testWidgets('取消添加宠物不增加数量', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/manage');
    final before = container.read(petsProvider).value!.length;
    await tester.tap(find.byKey(const Key('all-pets-add-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('species-cat')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pet-name-field')), '不保存');

    await tester.tap(find.text('取消').first);
    await tester.pumpAndSettle();

    expect(container.read(petsProvider).value, hasLength(before));
  });

  testWidgets('性别使用圆角胶囊多选一组件', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/add?species=cat');

    expect(find.byKey(const Key('pet-gender-choice')), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(4));
    expect(find.byType(DropdownButtonFormField<PetGender>), findsNothing);
  });

  testWidgets('胶囊选择值可以正确回填', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/pets/add?species=cat');
    final male = find.byKey(const Key('pet-gender-male'));

    await tester.ensureVisible(male);
    await tester.pumpAndSettle();
    await tester.tap(male);
    await tester.pump();

    expect(tester.widget<ChoiceChip>(male).selected, isTrue);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('pet-gender-unknown')))
          .selected,
      isFalse,
    );
  });

  testWidgets('选择面板取消不修改原值', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    expect(find.text('日常'), findsWidgets);
    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('cancel-app-choice')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('custom-record-type-field')), findsNothing);
    expect(find.text('日常'), findsWidgets);
  });

  testWidgets('选择项文字背景和点击区属于同一个滚动裁剪单元', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');
    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();

    final optionId = Uri.encodeComponent('日常');
    final surface = find.byKey(Key('app-choice-option-surface-$optionId'));
    final option = find.byKey(Key('app-choice-option-$optionId'));
    final options = find.byKey(const Key('app-choice-options'));
    final surfaceWidget = tester.widget<Material>(surface);
    final tile = tester.widget<ListTile>(option);

    expect(surfaceWidget.color, AppColors.orangeSoft);
    expect(surfaceWidget.clipBehavior, Clip.antiAlias);
    expect(tile.tileColor, Colors.transparent);
    expect(find.descendant(of: surface, matching: option), findsOneWidget);
    expect(
      find.descendant(of: surface, matching: find.text('日常')),
      findsOneWidget,
    );

    final viewportRect = tester.getRect(options);
    await tester.fling(options, const Offset(0, -650), 2400);
    await tester.pumpAndSettle();

    expect(surface.hitTestable(), findsNothing);
    if (surface.evaluate().isNotEmpty) {
      final surfaceRect = tester.getRect(surface);
      expect(
        surfaceRect.bottom <= viewportRect.top ||
            surfaceRect.top >= viewportRect.bottom,
        isTrue,
      );
    }
    expect(find.text('选择记录类型'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px 记录类型面板快速滚动无残留布局异常', (tester) async {
    final container = _container();
    await _pump(
      tester,
      container,
      initialLocation: '/records/add',
      size: const Size(320, 700),
    );
    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();

    final options = find.byKey(const Key('app-choice-options'));
    await tester.drag(options, const Offset(0, -180));
    await tester.pump();
    await tester.fling(options, const Offset(0, 500), 2200);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app-choice-sheet')), findsOneWidget);
    expect(find.text('选择记录类型'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px 下统一选择组件无横向溢出', (tester) async {
    final container = _container();
    await _pump(
      tester,
      container,
      initialLocation: '/pets/add?species=cat',
      size: const Size(320, 700),
    );

    expect(find.byKey(const Key('pet-gender-choice')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('页面不再构建旧式下拉和悬浮菜单', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');

    expect(
      find.byWidgetPredicate(
        (widget) => widget is DropdownButton || widget is PopupMenuButton,
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-choice-sheet')), findsOneWidget);
  });

  testWidgets('完成关联照护任务后显示统一轻量成功提示', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    final complete = find.byKey(
      const Key('complete-reminder-task-reminder-cat-1'),
    );

    await tester.tap(complete);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app-success-feedback')), findsOneWidget);
    expect(find.text('已完成关联照护任务'), findsOneWidget);
  });

  testWidgets('重复提醒完成后下一 occurrence 保持可操作', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    final complete = find.byKey(
      const Key('complete-reminder-task-reminder-cat-1'),
    );
    await tester.tap(complete);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const Key('complete-reminder-task-reminder-cat-1')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('重复提醒完成后不计为已终止的提醒', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    expect(find.text('提醒 2'), findsOneWidget);
    expect(find.text('关联任务已完成 0'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('complete-reminder-task-reminder-cat-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('提醒 2'), findsOneWidget);
    expect(find.text('关联任务已完成 0'), findsOneWidget);
  });

  testWidgets('重复提醒的已完成 occurrence 不允许撤销', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');
    final initialTask = container
        .read(careLoopProvider)
        .tasks
        .firstWhere((task) => task.sourceReminderId == 'reminder-cat-1');
    final complete = find.byKey(
      const Key('complete-reminder-task-reminder-cat-1'),
    );
    await tester.tap(complete);
    await tester.pumpAndSettle();
    final completionCount = container.read(careLoopProvider).completions.length;
    final duplicateResult = await container
        .read(careLoopProvider.notifier)
        .completeTaskPersisted(taskId: initialTask.id);
    await tester.pumpAndSettle();
    expect(duplicateResult.outcome, CareActionOutcome.alreadyResolved);
    expect(
      container.read(careLoopProvider).completions,
      hasLength(completionCount),
    );
    expect(complete, findsOneWidget);
    expect(tester.widget<IconButton>(complete).onPressed, isNotNull);
  });

  testWidgets('提醒完成事实只写入 CareTask 与 CareCompletion', (tester) async {
    final repository = _MutableReminderRepository(mockReminders)
      ..failUpsert = true;
    final container = _container(reminderRepository: repository);
    await _pump(tester, container, initialLocation: '/reminders');
    final initialCompletionCount = container
        .read(careLoopProvider)
        .completions
        .length;

    await tester.tap(
      find.byKey(const Key('complete-reminder-task-reminder-cat-1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('无法完成对应照护任务，请重试'), findsNothing);
    expect(repository.upsertCalls, 0);
    expect(
      container.read(careLoopProvider).completions,
      hasLength(initialCompletionCount + 1),
    );
  });

  testWidgets('快速点击提醒完成只写入一次且无异常', (tester) async {
    final repository = _MutableReminderRepository(mockReminders);
    final container = _container(reminderRepository: repository);
    await _pump(tester, container, initialLocation: '/reminders');
    final complete = find.byKey(
      const Key('complete-reminder-task-reminder-cat-1'),
    );
    final initialCompletionCount = container
        .read(careLoopProvider)
        .completions
        .length;

    await tester.tap(complete);
    await tester.tap(complete, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(repository.upsertCalls, 0);
    expect(
      container.read(careLoopProvider).completions,
      hasLength(initialCompletionCount + 1),
    );
    expect(tester.takeException(), isNull);
  });
}
