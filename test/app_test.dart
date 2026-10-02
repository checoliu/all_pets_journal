import 'dart:async';
import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/records/data/in_memory_record_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_record_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

class _MutablePetRepository implements PetRepository {
  _MutablePetRepository(Iterable<Pet> pets) : _pets = List.of(pets);

  List<Pet> _pets;
  final _changes = StreamController<List<Pet>>.broadcast();

  @override
  Stream<List<Pet>> watchAllPets() async* {
    yield List.unmodifiable(_pets);
    yield* _changes.stream;
  }

  void replace(Iterable<Pet> pets) {
    _pets = List.of(pets);
    _changes.add(List.unmodifiable(_pets));
  }

  @override
  Future<List<Pet>> getAllPets() async => List.unmodifiable(_pets);

  @override
  Future<Pet?> getPetById(String id) async {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) async {
    replace([..._pets, pet]);
    return pet;
  }

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) async {
    replace([
      for (final item in _pets)
        if (item.id == pet.id) pet else item,
    ]);
    return pet;
  }

  @override
  Future<void> deletePet({
    required String operationId,
    required String id,
  }) async {
    replace(_pets.where((pet) => pet.id != id));
  }

  @override
  Future<int> countPets() async => _pets.length;

  Future<void> close() => _changes.close();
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
      overrides: seededPersistenceOverrides(),
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('返回用户默认冷启动直接进入首页', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: seededPersistenceOverrides(),
        child: const AllPetsJournalApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-page')), findsOneWidget);
    expect(find.byKey(const Key('splash-page')), findsNothing);
  });

  testWidgets('全部宠物在列表变化时不会在 build 中修改选择集', (tester) async {
    final repository = _MutablePetRepository(mockPets);
    addTearDown(repository.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: seededPersistenceOverrides(petRepository: repository),
        child: const AllPetsJournalApp(initialLocation: '/pets/manage'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('toggle-batch-pet-management')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('batch-select-pet-pet-cat')));
    await tester.pumpAndSettle();
    expect(find.text('已选择 1 个档案'), findsOneWidget);

    await repository.deletePet(
      operationId: 'remove-selected-pet-from-test',
      id: 'pet-cat',
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('已选择 0 个档案'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('batch-delete-pets-button')),
          )
          .onPressed,
      isNull,
    );

    repository.replace(mockPets);
    await tester.pumpAndSettle();

    expect(find.text('已选择 1 个档案'), findsOneWidget);
    expect(
      tester
          .widget<Checkbox>(find.byKey(const Key('batch-select-pet-pet-cat')))
          .value,
      isTrue,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('batch-delete-pets-button')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('App 可以正常启动', (tester) async {
    await _pumpApp(tester, initialLocation: '/splash');

    expect(find.byKey(const Key('splash-page')), findsOneWidget);
    expect(find.text('万宠日记'), findsOneWidget);
    expect(find.text('进入万宠日记'), findsOneWidget);
  });

  testWidgets('启动页直接进入本地模式且不展示假登录表单', (tester) async {
    await _pumpApp(tester, initialLocation: '/splash');

    await tester.tap(find.byKey(const Key('splash-continue-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-page')), findsOneWidget);
    expect(find.text('登录'), findsNothing);
    expect(find.text('注册'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('我的页面准确说明本地模式且不显示 Web 原型或演示账号', (tester) async {
    await _pumpApp(tester, initialLocation: '/profile');

    expect(find.text('本地使用模式'), findsOneWidget);
    expect(find.text('未登录'), findsOneWidget);
    expect(find.textContaining('Web 原型'), findsNothing);
    expect(find.text('演示账号'), findsNothing);
    expect(find.text('退出演示账号'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('open-local-mode-info')));
    await tester.tap(find.byKey(const Key('open-local-mode-info')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('local-mode-page')), findsOneWidget);
    expect(find.text('无需账号即可使用'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('底部导航可以切换并保留四个入口', (tester) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('home-page')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-calendar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-ai')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ai-page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-page')), findsOneWidget);
  });

  testWidgets('当前宠物切换后首页内容同步变化', (tester) async {
    await _pumpApp(tester);

    expect(find.text('糯米'), findsWidgets);
    expect(find.text('驱虫'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pet-option-pet-dog')));
    await tester.pumpAndSettle();

    expect(find.text('可乐'), findsWidgets);
    expect(find.text('散步'), findsOneWidget);
    expect(find.text('傍晚散步'), findsOneWidget);
  });

  testWidgets('首页标题区域不再显示添加宠物加号', (tester) async {
    await _pumpApp(tester);

    expect(find.byKey(const Key('home-add-pet-button')), findsNothing);
    expect(find.text('今天也好好陪伴'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('切换宠物页面仍可进入添加宠物流程', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    final addPetEntry = find.byKey(const Key('switcher-add-pet-button'));
    expect(addPetEntry, findsOneWidget);

    await tester.tap(addPetEntry);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pet-species-page')), findsOneWidget);
  });

  testWidgets('小万入口不伪造已读取当前宠物的回复', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pet-option-pet-bird')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav-ai')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('ai-page')), findsOneWidget);
    expect(find.text('小万还在准备中'), findsOneWidget);
    expect(find.textContaining('已经了解'), findsNothing);
    expect(find.textContaining('鹦鹉'), findsNothing);
    expect(find.byKey(const Key('ai-send-button')), findsOneWidget);
  });

  testWidgets('主要页面可以打开并返回', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('open-pet-profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pet-profile-page')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-reminders')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminders-page')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-all-pets')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('all-pets-page')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final feedingAction = find.byKey(const Key('quick-action-喂食'));
    await tester.ensureVisible(feedingAction);
    await tester.tap(feedingAction);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-record-page')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('宠物档案在没有记录时显示明确成长空状态', (tester) async {
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(),
        currentPetRecordsProvider.overrideWithValue(const []),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/pets/profile'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pet-profile-empty-history')), findsOneWidget);
    expect(find.text('还没有成长记录'), findsOneWidget);
    expect(find.text('记录一次日常，它会出现在这里。'), findsOneWidget);
    expect(find.text('添加记录'), findsOneWidget);
  });

  testWidgets('一条已保存记录在首页日历和档案中保持同一宠物与时间', (tester) async {
    final container = ProviderContainer(
      overrides: seededPersistenceOverrides(),
    );
    addTearDown(container.dispose);
    final occurredAt = DateTime.now().toLocal().subtract(
      const Duration(days: 1),
    );
    final created = await container
        .read(recordListProvider.notifier)
        .create(
          operationId: 'cross-surface-record',
          petId: mockPets.first.id,
          type: PetRecordType.custom,
          customTypeName: '剪指甲',
          title: '完成修剪',
          content: '状态稳定',
          occurredAt: occurredAt,
        );
    expect(created, isNotNull);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    final dateLabel = '${occurredAt.month}月${occurredAt.day}日';
    expect(find.text('完成修剪'), findsOneWidget);
    expect(find.text('剪指甲'), findsOneWidget);
    expect(find.text(dateLabel), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-calendar')));
    await tester.pumpAndSettle();
    if (occurredAt.month != DateTime.now().toLocal().month) {
      await tester.tap(find.byTooltip('上个月'));
      await tester.pumpAndSettle();
    }
    final recordedDay = find.byKey(
      Key(
        'calendar-day-${occurredAt.year}-${occurredAt.month}-${occurredAt.day}',
      ),
    );
    await tester.ensureVisible(recordedDay);
    await tester.tap(recordedDay);
    await tester.pumpAndSettle();
    expect(find.text('完成修剪'), findsOneWidget);
    expect(find.text('剪指甲'), findsOneWidget);
    expect(find.text(dateLabel), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-pet-profile')));
    await tester.pumpAndSettle();
    expect(find.text('完成修剪'), findsOneWidget);
    expect(find.text('$dateLabel · 剪指甲'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pet-switch-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pet-option-pet-dog')));
    await tester.pumpAndSettle();
    expect(find.text('完成修剪'), findsNothing);
  });

  testWidgets('缺失或损坏记录照片不会隐藏首页的记录文字和时间', (tester) async {
    final occurredAt = DateTime(2025, 8, 6, 9);
    final record = PetRecord(
      id: 'record-missing-media',
      petId: mockPets.first.id,
      type: PetRecordType.dailyNote,
      title: '照片暂不可用的记录',
      content: '文字仍应可读',
      occurredAt: occurredAt,
    );
    const assetId = 'missing-record-media';
    const corruptAssetId = 'corrupt-record-media';
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(
          recordRepository: InMemoryRecordRepository([record]),
        ),
        recordMediaForRecordProvider(record.id).overrideWith(
          (ref) => Stream.value([
            PetRecordMedia(
              recordId: record.id,
              asset: MediaAsset(
                id: assetId,
                mediaType: MediaType.image,
                localStorageKey: 'pet_media/missing.png',
                createdAt: occurredAt,
              ),
              sortOrder: 0,
              createdAt: occurredAt,
            ),
            PetRecordMedia(
              recordId: record.id,
              asset: MediaAsset(
                id: corruptAssetId,
                mediaType: MediaType.image,
                localStorageKey: 'pet_media/corrupt.png',
                createdAt: occurredAt,
              ),
              sortOrder: 1,
              createdAt: occurredAt,
            ),
          ]),
        ),
        recordMediaBytesProvider(assetId).overrideWith((ref) async => null),
        recordMediaBytesProvider(
          corruptAssetId,
        ).overrideWith((ref) async => Uint8List.fromList([0])),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/home'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('record-media-missing-record-media')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('record-media-corrupt-record-media')),
      findsOneWidget,
    );
    expect(find.text('照片暂不可用的记录'), findsOneWidget);
    expect(find.text('文字仍应可读'), findsOneWidget);
    expect(find.text('8月6日'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNWidgets(2));
  });

  testWidgets('帮助与反馈支持校验、模拟提交和取消返回', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    final helpEntry = find.byKey(const Key('open-help-feedback'));
    await tester.ensureVisible(helpEntry);
    await tester.tap(helpEntry);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('help-feedback-page')), findsOneWidget);
    expect(find.textContaining('首页、日历、小万、我的'), findsOneWidget);
    expect(find.textContaining('当前不会上传宠物资料、记录或媒体'), findsOneWidget);
    expect(find.textContaining('只在 App 内展示提醒'), findsOneWidget);
    expect(find.textContaining('不会连接后端'), findsOneWidget);

    final submitButton = find.byKey(const Key('submit-feedback-button'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    expect(find.text('请填写反馈内容'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('feedback-content-field')),
      '希望日历可以快速回到今天',
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('已检查本地反馈内容，未发送'), findsOneWidget);
    expect(find.textContaining('已提交'), findsNothing);
    expect(find.textContaining('已发送'), findsNothing);

    final feedbackFields = tester.widgetList<TextFormField>(
      find.byType(TextFormField),
    );
    expect(feedbackFields, hasLength(1));
    expect(find.text('反馈内容 *'), findsOneWidget);
    expect(find.textContaining('手机号'), findsNothing);
    expect(find.textContaining('邮箱'), findsNothing);

    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-page')), findsOneWidget);
  });

  testWidgets('隐私关于为信息行且取消清除数据保持当前页面', (tester) async {
    await _pumpApp(tester, initialLocation: '/profile');

    for (final key in [
      const Key('privacy-info-row'),
      const Key('about-info-row'),
    ]) {
      final tile = tester.widget<ListTile>(find.byKey(key));
      expect(tile.onTap, isNull);
      expect(tile.trailing, isNull);
    }

    final expectedRows = [
      'App 内提醒',
      '默认重量单位',
      '帮助与反馈',
      '隐私政策与用户协议',
      '关于万宠日记',
      '小万与内容边界',
      '清除本地数据',
    ];
    for (final text in expectedRows) {
      expect(find.text(text), findsOneWidget);
    }

    final clearButton = find.byKey(const Key('clear-local-data-button'));
    await tester.ensureVisible(clearButton);
    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('destructive-confirm-cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-page')), findsOneWidget);
    expect(find.byKey(const Key('first-launch-page')), findsNothing);
    for (final text in expectedRows) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('320px 窄屏下四个主页面无明显溢出', (tester) async {
    await _pumpApp(tester, size: const Size(320, 700));

    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('nav-calendar')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('nav-ai')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('nav-profile')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
