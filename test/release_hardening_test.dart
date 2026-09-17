import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/calendar/calendar_page.dart'
    show calendarClockProvider;
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker_provider.dart';
import 'package:all_pets_journal/features/records/data/in_memory_record_repository.dart';
import 'package:all_pets_journal/features/records/data/record_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

Future<void> _pumpReleaseSurface(
  WidgetTester tester, {
  required String location,
  required Size size,
  double textScale = 1,
  PetRepository? petRepository,
  RecordRepository? recordRepository,
  ReminderRepository? reminderRepository,
  List<Override> overrides = const [],
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  _releaseDatabases[tester] = database;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...seededPersistenceOverrides(
          petRepository: petRepository,
          recordRepository: recordRepository,
          reminderRepository: reminderRepository,
        ),
        ...overrides,
        appDatabaseProvider.overrideWithValue(database),
        calendarClockProvider.overrideWithValue(() => _releaseNow),
      ],
      child: AllPetsJournalApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectNoException(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}

final _releaseDatabases = Expando<AppDatabase>('releaseDatabase');

void _releaseTestWidgets(
  String description,
  Future<void> Function(WidgetTester tester) callback,
) {
  testWidgets(description, (tester) async {
    try {
      await callback(tester);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      final database = _releaseDatabases[tester];
      if (database != null) {
        await database.close();
        _releaseDatabases[tester] = null;
        await tester.pump(const Duration(milliseconds: 1));
      }
    }
  });
}

PendingPetPhoto _releasePhoto(int index) => PendingPetPhoto(
  bytes: Uint8List.fromList(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    ),
  ),
  originalFileName: 'release-$index.png',
  mimeType: 'image/png',
  width: 1,
  height: 1,
);

class _ReleasePhotoPicker implements PetPhotoPicker {
  _ReleasePhotoPicker(this._results);

  final List<PendingPetPhoto?> _results;

  @override
  bool get isSupported => true;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async =>
      _results.isEmpty ? null : _results.removeAt(0);

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

const _longPetName = '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十';
const _longReminderLabel =
    '一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十一二三四五六七八九十';
const _longCustomRecordType = '一二三四五六七八九十一二三四五六七八九十';
final _releaseNow = DateTime(2026, 8, 1, 12);
const _responsiveViewports = [Size(320, 844), Size(390, 844), Size(430, 932)];

void main() {
  test('README describes the current local-first release boundary', () {
    final readme = File('README.md').readAsStringSync();

    expect(readme, contains('Flutter 原生本地优先 App'));
    expect(readme, contains('WEB-P0'));
    expect(readme, contains('Drift schema v4'));
    expect(readme, contains('小万'));
    expect(readme, isNot(contains('Chrome Web 为主')));
    expect(readme, isNot(contains('本地模拟数据')));
  });

  for (final size in _responsiveViewports) {
    for (final location in [
      '/home',
      '/calendar',
      '/ai',
      '/profile',
      '/reminders',
      '/records/add',
      '/pets/profile',
      '/help-feedback',
      '/pets/add?species=cat',
    ]) {
      _releaseTestWidgets(
        '$location 在 ${size.width.toInt()}x${size.height.toInt()} 下无溢出',
        (tester) async {
          await _pumpReleaseSurface(tester, location: location, size: size);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Unexpected layout error at $location, size=$size',
          );
        },
      );
    }
  }

  for (final location in ['/home', '/reminders', '/records/add', '/ai']) {
    _releaseTestWidgets('$location 在 200% 字体下保留主要操作', (tester) async {
      await _pumpReleaseSurface(
        tester,
        location: location,
        size: const Size(390, 844),
        textScale: 2,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'Unexpected layout error at $location with 200% text scale',
      );
      if (location == '/reminders') {
        expect(find.byKey(const Key('new-reminder-button')), findsOneWidget);
      }
    });
  }

  _releaseTestWidgets('最长宠物名和提醒标签在 200% 字体下可安全呈现', (tester) async {
    final now = _releaseNow;
    expect(_longPetName.length, 30);
    expect(_longReminderLabel.length, 60);
    await _pumpReleaseSurface(
      tester,
      location: '/reminders',
      size: const Size(390, 844),
      textScale: 2,
      petRepository: InMemoryPetRepository([
        mockPets.first.copyWith(name: _longPetName),
        ...mockPets.skip(1),
      ]),
      reminderRepository: InMemoryReminderRepository([
        PetReminder(
          id: 'release-long-reminder',
          petId: mockPets.first.id,
          title: _longReminderLabel,
          dueAt: now,
        ),
      ]),
    );

    expect(find.text('$_longPetName的待办'), findsOneWidget);
    expect(find.text(_longReminderLabel), findsOneWidget);
    _expectNoException(tester);
  });

  _releaseTestWidgets('最长自定义记录类型在 200% 字体下可安全呈现', (tester) async {
    final now = _releaseNow;
    expect(_longCustomRecordType.length, 20);
    await _pumpReleaseSurface(
      tester,
      location: '/calendar',
      size: const Size(390, 844),
      textScale: 2,
      petRepository: InMemoryPetRepository([
        mockPets.first.copyWith(name: _longPetName),
        ...mockPets.skip(1),
      ]),
      recordRepository: InMemoryRecordRepository([
        PetRecord(
          id: 'release-long-custom-type',
          petId: mockPets.first.id,
          type: PetRecordType.custom,
          customTypeName: _longCustomRecordType,
          title: '最长类型记录',
          occurredAt: now,
        ),
      ]),
    );

    expect(find.text('$_longPetName的记录与提醒'), findsOneWidget);
    expect(find.text(_longCustomRecordType), findsOneWidget);
    _expectNoException(tester);
  });

  _releaseTestWidgets('导航与禁用的小万发送按钮有可读语义', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpReleaseSurface(
      tester,
      location: '/ai',
      size: const Size(390, 844),
    );

    expect(find.bySemanticsLabel('发送，小万还在准备中'), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('nav-home'))).label,
      '首页\nTab 1 of 4',
    );
    expect(
      tester.getSemantics(find.byKey(const Key('nav-calendar'))).label,
      '日历\nTab 2 of 4',
    );
    expect(
      tester.getSemantics(find.byKey(const Key('nav-ai'))).label,
      '小万\nTab 3 of 4',
    );
    expect(
      tester.getSemantics(find.byKey(const Key('nav-profile'))).label,
      '我的\nTab 4 of 4',
    );
    semantics.dispose();
  });

  _releaseTestWidgets('四个主标签在窄屏仍可切换', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/home',
      size: const Size(320, 844),
    );

    for (final entry in [
      (const Key('nav-calendar'), const Key('calendar-page')),
      (const Key('nav-ai'), const Key('ai-page')),
      (const Key('nav-profile'), const Key('profile-page')),
      (const Key('nav-home'), const Key('home-page')),
    ]) {
      await tester.tap(find.byKey(entry.$1));
      await tester.pumpAndSettle();
      expect(find.byKey(entry.$2), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  _releaseTestWidgets('首启和添加宠物主操作在窄屏可继续进入建档流程', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/first-launch',
      size: const Size(320, 844),
    );
    await tester.tap(find.byKey(const Key('add-first-pet-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pet-species-page')), findsOneWidget);
    _expectNoException(tester);

    await tester.tap(find.byKey(const Key('species-cat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    expect(find.byKey(const Key('save-pet-button')), findsOneWidget);
    _expectNoException(tester);
  });

  _releaseTestWidgets('今日照护可切换范围并打开完成和跳过确认', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/home',
      size: const Size(390, 844),
    );

    await tester.tap(find.byKey(const Key('toggle-care-scope')));
    await tester.pumpAndSettle();
    expect(find.text('当前宠物'), findsOneWidget);
    _expectNoException(tester);

    await tester.tap(find.text('完成').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('complete-care-dialog')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle();
    _expectNoException(tester);

    await tester.tap(find.byTooltip('更多操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('跳过任务'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('skip-care-dialog')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle();
    _expectNoException(tester);
  });

  _releaseTestWidgets('添加记录保留键盘、时间、自定义类型和九张照片草稿', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/records/add',
      size: const Size(390, 844),
      overrides: [
        petPhotoPickerProvider.overrideWithValue(
          _ReleasePhotoPicker([
            for (var index = 0; index < 9; index++) _releasePhoto(index),
          ]),
        ),
        recordClockProvider.overrideWithValue(() => _releaseNow),
        recordDatePickerProvider.overrideWithValue(
          (_, _, _) async => DateTime(2026, 7, 25),
        ),
        recordTimePickerProvider.overrideWithValue(
          (_, _) async => const TimeOfDay(hour: 9, minute: 30),
        ),
      ],
    );

    await tester.tap(find.byKey(const Key('record-title-field')));
    await tester.enterText(
      find.byKey(const Key('record-title-field')),
      '长标签记录',
    );
    await tester.pumpAndSettle();
    _expectNoException(tester);

    await tester.tap(find.byKey(const Key('record-occurred-at')));
    await tester.pumpAndSettle();
    expect(find.text('7月25日 09:30'), findsOneWidget);
    _expectNoException(tester);

    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('app-choice-options')),
      const Offset(0, -1000),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(Key('app-choice-option-${Uri.encodeComponent('自定义')}')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('custom-record-type-field')), findsOneWidget);
    _expectNoException(tester);

    for (var index = 0; index < 9; index++) {
      await tester.ensureVisible(find.byKey(const Key('add-record-photo')));
      await tester.tap(find.byKey(const Key('add-record-photo')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('record-photo-$index')), findsOneWidget);
      _expectNoException(tester);
    }
    expect(find.byKey(const Key('record-photo-limit')), findsOneWidget);
  });

  _releaseTestWidgets('日历能呈现空日期和有记录日期', (tester) async {
    final today = _releaseNow;
    final record = PetRecord(
      id: 'release-calendar-record',
      petId: 'pet-cat',
      type: PetRecordType.custom,
      customTypeName: '超长自定义记录类型',
      title: '日历发布回归',
      occurredAt: today,
    );
    await _pumpReleaseSurface(
      tester,
      location: '/calendar',
      size: const Size(390, 844),
      overrides: [
        currentPetRecordsProvider.overrideWithValue([record]),
        currentPetRemindersProvider.overrideWithValue(const []),
      ],
    );
    expect(find.text('日历发布回归'), findsOneWidget);
    _expectNoException(tester);

    final emptyDay = today.day == 1 ? 2 : 1;
    await tester.tap(
      find.byKey(Key('calendar-day-${today.year}-${today.month}-$emptyDay')),
    );
    await tester.pumpAndSettle();
    expect(find.text('这一天很安静'), findsOneWidget);
    _expectNoException(tester);

    await tester.tap(
      find.byKey(Key('calendar-day-${today.year}-${today.month}-${today.day}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('日历发布回归'), findsOneWidget);
    _expectNoException(tester);
  });

  _releaseTestWidgets('宠物档案在空历史时保留明确状态', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/pets/profile',
      size: const Size(390, 844),
      overrides: [currentPetRecordsProvider.overrideWithValue(const [])],
    );
    expect(find.byKey(const Key('pet-profile-empty-history')), findsOneWidget);
    _expectNoException(tester);
  });

  _releaseTestWidgets('提醒可新建并打开更多、编辑和删除确认', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/reminders',
      size: const Size(390, 844),
    );
    await tester.tap(find.byKey(const Key('new-reminder-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('new-reminder-dialog')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.byKey(const Key('cancel-new-reminder')));
    await tester.pumpAndSettle();
    _expectNoException(tester);

    await tester.tap(find.byKey(const Key('reminder-more-reminder-cat-1')));
    await tester.pumpAndSettle();
    expect(find.text('编辑提醒'), findsOneWidget);
    expect(find.text('删除提醒'), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.text('编辑提醒'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-reminder-dialog')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.byKey(const Key('cancel-new-reminder')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reminder-more-reminder-cat-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除提醒'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-reminder-dialog')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.text('取消').last);
    await tester.pumpAndSettle();
    _expectNoException(tester);
  });

  _releaseTestWidgets('设置清除确认和帮助反馈键盘可以安全关闭', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/profile',
      size: const Size(390, 844),
    );
    final clear = find.byKey(const Key('clear-local-data-button'));
    await tester.ensureVisible(clear);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('destructive-confirm-continue')),
      findsOneWidget,
    );
    _expectNoException(tester);
    await tester.tap(find.byKey(const Key('destructive-confirm-cancel')));
    await tester.pumpAndSettle();
    _expectNoException(tester);

    await tester.tap(find.byKey(const Key('open-help-feedback')));
    await tester.pumpAndSettle();
    final feedbackField = find.byKey(const Key('feedback-content-field'));
    await tester.ensureVisible(feedbackField);
    await tester.tap(feedbackField);
    await tester.enterText(feedbackField, '键盘回归检查');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feedback-content-field')), findsOneWidget);
    _expectNoException(tester);
    await tester.tap(find.text('取消').first);
    await tester.pumpAndSettle();
    _expectNoException(tester);
  });

  _releaseTestWidgets('小万建议和键盘完成入口可用且不发送', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/ai',
      size: const Size(390, 844),
    );
    await tester.tap(find.byKey(const Key('ai-suggestion-0')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      '这几天能拍成什么故事？',
    );
    _expectNoException(tester);
    await tester.tap(find.byKey(const Key('xiaowan-keyboard-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('xiaowan-keyboard-toolbar')), findsNothing);
    _expectNoException(tester);
  });

  _releaseTestWidgets('小万草稿可以添加到九张并保留上限', (tester) async {
    await _pumpReleaseSurface(
      tester,
      location: '/ai',
      size: const Size(390, 844),
      overrides: [
        petPhotoPickerProvider.overrideWithValue(
          _ReleasePhotoPicker([
            for (var index = 0; index < 9; index++) _releasePhoto(index),
          ]),
        ),
      ],
    );
    for (var index = 0; index < 9; index++) {
      await tester.tap(find.byKey(const Key('ai-attachment-button')));
      await tester.pumpAndSettle();
      expect(find.text('${index + 1}/9 张'), findsOneWidget);
      _expectNoException(tester);
    }
    expect(find.text('9/9 张'), findsOneWidget);
    expect(find.bySemanticsLabel('最多添加 9 张照片'), findsOneWidget);
  });
}
