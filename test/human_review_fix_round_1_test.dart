import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/widgets/app_time_picker.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 7, 26, 10);

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  String initialLocation = '/home',
  Size size = const Size(390, 844),
  List<Pet>? pets,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = InMemoryPetRepository(pets ?? mockPets);
  final container = ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(petRepository: repository),
      careClockProvider.overrideWithValue(() => _fixedNow),
      recordClockProvider.overrideWithValue(() => _fixedNow),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

List<Pet> _manyPets() => [
  mockPets.first,
  for (var index = 1; index < 18; index++)
    mockPets.first.copyWith(id: 'pet-many-$index', name: '伙伴 $index'),
];

void main() {
  testWidgets('宠物切换页只让中段列表滚动并裁剪固定区域', (tester) async {
    final container = await _pumpApp(tester, pets: _manyPets());

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();

    final header = find.byKey(const Key('pet-switcher-header'));
    final viewport = find.byKey(const Key('pet-switcher-list-viewport'));
    final footer = find.byKey(const Key('pet-switcher-footer'));
    expect(header, findsOneWidget);
    expect(viewport, findsOneWidget);
    expect(footer, findsOneWidget);
    expect(
      find.ancestor(of: viewport, matching: find.byType(ClipRect)),
      findsWidgets,
    );

    final headerBefore = tester.getRect(header);
    final footerBefore = tester.getRect(footer);
    final viewportRect = tester.getRect(viewport);
    expect(viewportRect.top, greaterThanOrEqualTo(headerBefore.bottom));
    expect(viewportRect.bottom, lessThanOrEqualTo(footerBefore.top));

    await tester.drag(viewport, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.getRect(header), headerBefore);
    expect(tester.getRect(footer), footerBefore);

    final target = find.byKey(const Key('pet-option-pet-many-17'));
    for (var attempt = 0; attempt < 6 && target.evaluate().isEmpty; attempt++) {
      await tester.drag(viewport, const Offset(0, -320));
      await tester.pumpAndSettle();
    }
    expect(target, findsOneWidget);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(container.read(currentPetProvider)?.id, 'pet-many-17');
  });

  testWidgets('完成备注输入保持紧凑并继续限制 120 字', (tester) async {
    await _pumpApp(tester);
    final complete = find.byKey(const Key('complete-task-care-cat-water'));
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();

    final label = find.byKey(const Key('care-completion-note-label'));
    final note = find.byKey(const Key('care-completion-note'));
    expect(label, findsOneWidget);
    final field = tester.widget<TextField>(note);
    expect(field.maxLines, 2);
    expect(field.decoration?.labelText, isNull);
    expect(field.decoration?.hintText, '例如：状态正常');
    expect(
      tester.getBottomLeft(label).dy,
      lessThanOrEqualTo(tester.getTopLeft(note).dy),
    );
    expect(tester.getSize(note).height, lessThanOrEqualTo(68));

    await tester.enterText(note, '');
    expect(field.controller?.text, isEmpty);
    await tester.enterText(note, '状态正常');
    expect(field.controller?.text, '状态正常');
    await tester.enterText(note, '第一行\n第二行');
    expect(field.controller?.text, '第一行\n第二行');
    await tester.enterText(note, '字' * 120);
    expect(field.controller?.text.characters.length, 120);
    await tester.enterText(note, '字' * 121);
    expect(field.controller?.text.characters.length, 120);
  });

  testWidgets('软件键盘打开时完成弹窗的标题、备注与操作仍可见', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    final complete = find.byKey(const Key('complete-task-care-cat-water'));
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();

    final note = find.byKey(const Key('care-completion-note'));
    await tester.tap(note);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(find.text('确认完成'), findsWidgets);
    expect(find.text('执行人：我'), findsOneWidget);
    expect(find.byKey(const Key('care-completion-note-label')), findsOneWidget);
    expect(note, findsOneWidget);
    final confirm = find.byKey(const Key('confirm-care-completion'));
    expect(confirm, findsOneWidget);
    expect(tester.getBottomRight(confirm).dy, lessThanOrEqualTo(844 - 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px 宠物切换中段可滚动且固定区域无溢出', (tester) async {
    await _pumpApp(tester, size: const Size(320, 700), pets: _manyPets());

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    final viewport = find.byKey(const Key('pet-switcher-list-viewport'));
    final footer = find.byKey(const Key('pet-switcher-footer'));
    await tester.drag(viewport, const Offset(0, -480));
    await tester.pumpAndSettle();

    expect(footer, findsOneWidget);
    expect(tester.getBottomRight(footer).dx, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });

  testWidgets('200% 字号下完成弹窗输入与操作仍可访问', (tester) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await _pumpApp(tester, size: const Size(390, 844));
    final complete = find.byKey(const Key('complete-task-care-cat-water'));
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('care-completion-note')), findsOneWidget);
    expect(find.byKey(const Key('confirm-care-completion')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('已完成照护标题清晰可读且不使用删除线', (tester) async {
    await _pumpApp(tester);

    final title = tester.widget<Text>(find.text('早餐').first);
    expect(title.style?.decoration, isNot(TextDecoration.lineThrough));
  });

  testWidgets('中文系统语言下 Material 日期选择器显示中文', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [
      Locale('zh', 'CN'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await _pumpApp(
      tester,
      initialLocation: '/records/add',
      size: const Size(320, 700),
    );

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(find.textContaining('2026年7月'), findsOneWidget);
  });

  testWidgets('英文系统语言下 Material 日期选择器显示英文', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await _pumpApp(tester, initialLocation: '/records/add');

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();

    expect(find.text('July 2026'), findsOneWidget);
  });

  testWidgets('时间轮盘使用柔和选中带且 23 点可滚动到 0 点确认', (tester) async {
    TimeOfDay? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              selected = await showAppTimePicker(
                context: context,
                initialTime: const TimeOfDay(hour: 23, minute: 58),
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

    expect(
      find.byKey(const Key('app-time-picker-selection-band')),
      findsOneWidget,
    );
    final picker = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(picker.selectionOverlayBuilder, isNotNull);
    final overlay = picker.selectionOverlayBuilder!(
      tester.element(find.byType(CupertinoDatePicker)),
      selectedIndex: 0,
      columnCount: 2,
    );
    expect(overlay, isNull);

    picker.onDateTimeChanged(DateTime(2000, 1, 2, 0, 7));
    await tester.tap(find.byKey(const Key('app-time-picker-confirm')));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 0, minute: 7));
  });

  testWidgets('时间选择器键盘输入、取消和确认行为保持不变', (tester) async {
    TimeOfDay? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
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
    await tester.tap(find.byKey(const Key('app-time-picker-cancel')));
    await tester.pumpAndSettle();
    expect(selected, isNull);

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-time-manual-toggle')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('app-time-manual-field')),
      '06:42',
    );
    await tester.tap(find.byKey(const Key('app-time-picker-confirm')));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 6, minute: 42));
  });
}
