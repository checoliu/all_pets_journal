import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker_provider.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

void main() {
  testWidgets('记录照片可逐张选择、预览、移除并在九张时停止添加', (tester) async {
    final picker = _QueuePhotoPicker();
    final container = _container(picker);
    await _pump(tester, container);

    for (var index = 0; index < 9; index++) {
      final add = find.byKey(const Key('add-record-photo'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('record-photo-limit')), findsOneWidget);
    expect(find.byKey(const Key('add-record-photo')), findsNothing);
    expect(picker.calls, 9);

    final remove = find.byKey(const Key('remove-record-photo-0'));
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-record-photo')), findsOneWidget);
    expect(find.byKey(const Key('record-photo-limit')), findsNothing);
    expect(find.byKey(const Key('record-photo-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消图片选择和取消整张表单都不创建记录', (tester) async {
    final picker = _QueuePhotoPicker(cancelFirst: true);
    final container = _container(picker);
    await _pump(tester, container);

    final add = find.byKey(const Key('add-record-photo'));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record-photo-0')), findsNothing);

    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record-photo-0')), findsOneWidget);

    await tester.tap(find.text('取消').first);
    await tester.pumpAndSettle();
    expect(container.read(recordListProvider), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消后续图片选择会保留已有草稿内容和照片', (tester) async {
    final picker = _QueuePhotoPicker(cancelOnCalls: const {2});
    final container = _container(picker);
    await _pump(tester, container);

    await tester.enterText(find.byKey(const Key('record-title-field')), '午后观察');
    await tester.enterText(
      find.byKey(const Key('record-content-field')),
      '已经选择的照片不能丢失',
    );
    final add = find.byKey(const Key('add-record-photo'));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('record-photo-0')), findsOneWidget);

    await tester.tap(add);
    await tester.pumpAndSettle();

    expect(find.text('午后观察'), findsOneWidget);
    expect(find.text('已经选择的照片不能丢失'), findsOneWidget);
    expect(find.byKey(const Key('record-photo-0')), findsOneWidget);
    expect(find.byKey(const Key('record-photo-1')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('记录照片草稿在 320px 宽度不横向溢出', (tester) async {
    final picker = _QueuePhotoPicker();
    final container = _container(picker);
    await _pump(tester, container, size: const Size(320, 780));

    for (var index = 0; index < 4; index++) {
      final add = find.byKey(const Key('add-record-photo'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('record-photo-3')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

ProviderContainer _container(PetPhotoPicker picker) => ProviderContainer(
  overrides: [
    ...seededPersistenceOverrides(),
    petPhotoPickerProvider.overrideWithValue(picker),
    recordClockProvider.overrideWithValue(() => DateTime(2025, 9, 2, 10)),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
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
      child: const AllPetsJournalApp(initialLocation: '/records/add'),
    ),
  );
  await tester.pumpAndSettle();
}

class _QueuePhotoPicker implements PetPhotoPicker {
  _QueuePhotoPicker({this.cancelFirst = false, this.cancelOnCalls = const {}});

  final bool cancelFirst;
  final Set<int> cancelOnCalls;
  int calls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async {
    calls += 1;
    if ((cancelFirst && calls == 1) || cancelOnCalls.contains(calls)) {
      return null;
    }
    return PendingPetPhoto(
      bytes: Uint8List.fromList(_onePixelPng),
      originalFileName: 'record-$calls.png',
      mimeType: 'image/png',
      width: 1,
      height: 1,
    );
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

const _onePixelPng = <int>[
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
  0x00,
  0x00,
  0x0d,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x04,
  0x00,
  0x00,
  0x00,
  0xb5,
  0x1c,
  0x0c,
  0x02,
  0x00,
  0x00,
  0x00,
  0x0b,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0xda,
  0x63,
  0xfc,
  0xff,
  0x1f,
  0x00,
  0x03,
  0x03,
  0x02,
  0x00,
  0xee,
  0xfe,
  0xdf,
  0xb5,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4e,
  0x44,
  0xae,
  0x42,
  0x60,
  0x82,
];
