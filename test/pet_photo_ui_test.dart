import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/media_asset_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker_provider.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_photo_setup_card.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_vision_client.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_vision_providers.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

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

PendingPetPhoto _photo() => PendingPetPhoto(
  bytes: Uint8List.fromList(_onePixelPng),
  originalFileName: 'selected.png',
  mimeType: 'image/png',
  width: 1,
  height: 1,
);

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int attempts = 30,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('等待组件出现超时：$finder');
}

Future<void> _pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  int attempts = 30,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isEmpty) return;
  }
  fail('等待组件关闭超时：$finder');
}

void main() {
  testWidgets('选择真实照片后卡片预览图片并提供更换和移除操作', (tester) async {
    var pickCalls = 0;
    var removeCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PetPhotoSetupCard(
            photo: _photo(),
            isPicking: false,
            pickerSupported: true,
            onPick: () => pickCalls += 1,
            onRemove: () => removeCalls += 1,
            onPreview: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('selected-pet-photo-preview')), findsOneWidget);
    expect(find.text('更换照片'), findsOneWidget);
    expect(find.text('移除照片'), findsOneWidget);
    await tester.tap(find.text('更换照片'));
    await tester.tap(find.text('移除照片'));
    expect(pickCalls, 1);
    expect(removeCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点击中央添加照片区域只调用一次 picker', (tester) async {
    var pickCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PetPhotoSetupCard(
            isPicking: false,
            pickerSupported: true,
            onPick: () => pickCalls += 1,
            onRemove: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('add-pet-empty-portrait')));
    await tester.pump();

    expect(pickCalls, 1);
  });

  testWidgets('无照片状态保持可跳过且 320px 不溢出', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PetPhotoSetupCard(
              isPicking: false,
              pickerSupported: true,
              onPick: () {},
              onRemove: () {},
              onPreview: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('从相册选择'), findsOneWidget);
    expect(find.text('可跳过'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'picker contract returns a transient photo and cancellation returns null',
    () async {
      final picker = _FakePetPhotoPicker([_photo(), null]);
      expect(await picker.pickFromGallery(), isNotNull);
      expect(await picker.pickFromGallery(), isNull);
    },
  );

  testWidgets('添加宠物选择照片后只在保存时建立 MediaAsset 和头像引用', (tester) async {
    final pets = InMemoryPetRepository(const []);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(
          _FakePetPhotoPicker([_photo()]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/first-launch'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-first-pet-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('species-cat')));
    await tester.pumpAndSettle();

    expect(media.items, isEmpty);
    await tester.tap(find.byKey(const Key('add-pet-empty-portrait')));
    await tester.pump();
    expect(find.byKey(const Key('selected-pet-photo-preview')), findsOneWidget);
    expect(media.items, isEmpty, reason: '选择和预览阶段不得留下永久资产');

    await tester.enterText(find.byKey(const Key('pet-name-field')), '照片伙伴');
    final breedField = find.byKey(const Key('pet-breed-field'));
    await tester.ensureVisible(breedField);
    await tester.tap(breedField);
    await tester.pumpAndSettle();
    final breed = find.byKey(const Key('breed-option-cat-british-shorthair'));
    await tester.ensureVisible(breed);
    await tester.tap(breed);
    await tester.pump();
    final save = find.byKey(const Key('save-pet-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final created = (await pets.getAllPets()).single;
    expect(created.avatarMediaId, isNotNull);
    expect(media.items, hasLength(1));
    expect(storage.items, hasLength(1));
    expect(created.name, '照片伙伴');
    expect(tester.takeException(), isNull);
  });

  testWidgets('照片建档页点击照片槽只选择一次并显示真实预览', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    final vision = _FakePetVisionClient(isAvailable: false);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(),
        petPhotoPickerProvider.overrideWithValue(picker),
        petVisionClientProvider.overrideWithValue(vision),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(
          initialLocation: '/pets/profile-draft-preview',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('draft-pet-portrait')));
    await tester.pump();

    expect(picker.pickCalls, 1);
    expect(
      find.byKey(const Key('draft-selected-photo-preview')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('request-xiaowan-vision')), findsOneWidget);
    expect(find.text('小万还在准备中'), findsOneWidget);
    expect(vision.requestCalls, 0, reason: '仅选择照片不得自动发送给任何 AI 服务');
    expect(tester.takeException(), isNull);
  });

  testWidgets('显式点击可用 Vision 行动后才生成待人工检查草稿', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    final vision = _FakePetVisionClient(
      isAvailable: true,
      response: const PetVisionDraftResponse(
        speciesCandidate: PetProfileCandidate(
          value: PetSpecies.cat,
          confidence: PetProfileDraftConfidence.high,
        ),
        breedCandidate: PetProfileCandidate(
          value: '可能是英短',
          confidence: PetProfileDraftConfidence.medium,
        ),
      ),
    );
    final pets = InMemoryPetRepository(const []);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        petPhotoPickerProvider.overrideWithValue(picker),
        petVisionClientProvider.overrideWithValue(vision),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(
          initialLocation: '/pets/profile-draft-preview',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('draft-pet-portrait')));
    await tester.pump();
    expect(vision.requestCalls, 0);

    await tester.tap(find.byKey(const Key('request-xiaowan-vision')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(vision.requestCalls, 1);
    expect(find.byKey(const Key('draft-species-field')), findsOneWidget);
    expect(find.byKey(const Key('confirm-pet-profile-draft')), findsOneWidget);
    expect(await pets.countPets(), 0, reason: 'Vision result 不得绕过人工确认直接保存 Pet');
    expect(tester.takeException(), isNull);
  });

  testWidgets('全部宠物卡片照片槽选图一次并原地保存头像', (tester) async {
    final originalPet = mockPets.first.copyWith(clearAvatarMediaId: true);
    final pets = InMemoryPetRepository([originalPet]);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final picker = _FakePetPhotoPicker([_photo()]);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/pets/manage'),
      ),
    );
    await _pumpUntilFound(
      tester,
      find.byKey(Key('pet-photo-action-${originalPet.id}')),
    );

    await tester.tap(find.byKey(Key('pet-photo-action-${originalPet.id}')));
    await _pumpUntilFound(
      tester,
      find.bySemanticsLabel('管理${originalPet.name}的照片'),
    );

    final updated = await pets.getPetById(originalPet.id);
    expect(picker.pickCalls, 1);
    expect(updated?.avatarMediaId, isNotNull);
    expect(media.items, hasLength(1));
    expect(storage.items, hasLength(1));
    expect(find.byKey(const Key('all-pets-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('首页宠物照片槽通过统一入口选图并原地保存', (tester) async {
    final originalPet = mockPets.first.copyWith(clearAvatarMediaId: true);
    final pets = InMemoryPetRepository([originalPet]);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final picker = _FakePetPhotoPicker([_photo()]);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/home'),
      ),
    );
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('home-pet-photo-action')),
    );

    await tester.tap(find.byKey(const Key('home-pet-photo-action')));
    await _pumpUntilFound(
      tester,
      find.bySemanticsLabel('管理${originalPet.name}的照片'),
    );

    expect(picker.pickCalls, 1);
    expect((await pets.getPetById(originalPet.id))?.avatarMediaId, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('宠物档案照片槽通过统一入口选图并原地保存', (tester) async {
    final originalPet = mockPets.first.copyWith(clearAvatarMediaId: true);
    final pets = InMemoryPetRepository([originalPet]);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final picker = _FakePetPhotoPicker([_photo()]);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/pets/profile'),
      ),
    );
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('profile-pet-photo-action')),
    );

    await tester.tap(find.byKey(const Key('profile-pet-photo-action')));
    await _pumpUntilFound(
      tester,
      find.bySemanticsLabel('管理${originalPet.name}的照片'),
    );

    expect(picker.pickCalls, 1);
    expect((await pets.getPetById(originalPet.id))?.avatarMediaId, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消添加宠物不会建立永久照片资产', (tester) async {
    final pets = InMemoryPetRepository(const []);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(
          _FakePetPhotoPicker([_photo()]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/first-launch'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-first-pet-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('species-cat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-pet-photo-button')));
    await tester.pump();
    await tester.tap(find.text('取消').first);
    await tester.pumpAndSettle();

    expect(await pets.countPets(), 0);
    expect(media.items, isEmpty);
    expect(storage.items, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('编辑宠物可保存真实照片并立即回到原档案', (tester) async {
    final originalPet = mockPets.first.copyWith(clearAvatarMediaId: true);
    final pets = InMemoryPetRepository([originalPet]);
    final media = _MemoryMediaAssetRepository(() => pets);
    final storage = _MemoryMediaStorage();
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(
          _FakePetPhotoPicker([_photo()]),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/pets/profile'),
      ),
    );
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('edit-current-pet-button')),
    );
    await tester.tap(find.byKey(const Key('edit-current-pet-button')));
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('edit-pet-photo-section')),
    );

    await tester.tap(find.byKey(const Key('pick-pet-photo-button')));
    await tester.pump();
    expect(find.byKey(const Key('selected-pet-photo-preview')), findsOneWidget);
    final save = find.byKey(const Key('save-edit-pet'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _pumpUntilGone(tester, find.byKey(const Key('edit-pet-page')));

    final updated = await pets.getPetById(originalPet.id);
    expect(updated?.avatarMediaId, isNotNull);
    expect(media.items, hasLength(1));
    expect(storage.items, hasLength(1));
    expect(find.bySemanticsLabel('管理${originalPet.name}的照片'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('移除宠物照片后清除引用和无引用本地副本', (tester) async {
    const oldMediaId = 'media-old';
    const oldStorageKey = 'pet_media/media-old.png';
    final originalPet = mockPets.first.copyWith(avatarMediaId: oldMediaId);
    final pets = InMemoryPetRepository([originalPet]);
    final media = _MemoryMediaAssetRepository(() => pets)
      ..items[oldMediaId] = MediaAsset(
        id: oldMediaId,
        mediaType: MediaType.image,
        localStorageKey: oldStorageKey,
        mimeType: 'image/png',
        width: 1,
        height: 1,
        createdAt: DateTime.utc(2026, 8, 22),
      );
    final storage = _MemoryMediaStorage()
      ..items[oldStorageKey] = Uint8List.fromList(_onePixelPng);
    final container = ProviderContainer(
      overrides: [
        ...seededPersistenceOverrides(petRepository: pets),
        mediaAssetRepositoryProvider.overrideWithValue(media),
        mediaStorageServiceProvider.overrideWithValue(storage),
        petPhotoPickerProvider.overrideWithValue(_FakePetPhotoPicker(const [])),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AllPetsJournalApp(initialLocation: '/pets/profile'),
      ),
    );
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('edit-current-pet-button')),
    );
    await tester.tap(find.byKey(const Key('edit-current-pet-button')));
    await _pumpUntilFound(
      tester,
      find.byKey(const Key('edit-pet-photo-section')),
    );
    await tester.pump();

    final remove = find.byKey(const Key('remove-selected-pet-photo'));
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pump();
    final save = find.byKey(const Key('save-edit-pet'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await _pumpUntilGone(tester, find.byKey(const Key('edit-pet-page')));

    final updated = await pets.getPetById(originalPet.id);
    expect(updated?.avatarMediaId, isNull);
    expect(media.items, isEmpty);
    expect(storage.items, isEmpty);
    expect(find.bySemanticsLabel('为${originalPet.name}添加照片'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakePetPhotoPicker implements PetPhotoPicker {
  _FakePetPhotoPicker(this.results);

  final List<PendingPetPhoto?> results;
  int pickCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async {
    pickCalls += 1;
    return results.removeAt(0);
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

class _FakePetVisionClient implements PetVisionClient {
  _FakePetVisionClient({required this.isAvailable, this.response});

  @override
  final bool isAvailable;

  int requestCalls = 0;
  final PetVisionDraftResponse? response;

  @override
  Future<PetVisionDraftResponse> createDraft(PetVisionRequest request) async {
    requestCalls += 1;
    return response ?? (throw StateError('测试中不应调用 Vision client'));
  }
}

class _MemoryMediaAssetRepository implements MediaAssetRepository {
  _MemoryMediaAssetRepository(this.petRepository);

  final PetRepository Function() petRepository;
  final Map<String, MediaAsset> items = {};

  @override
  Future<MediaAsset> create(MediaAsset asset) async {
    items[asset.id] = asset;
    return asset;
  }

  @override
  Future<int> countPetReferences(String id) async =>
      (await petRepository().getAllPets())
          .where((pet) => pet.avatarMediaId == id)
          .length;

  @override
  Future<int> countRecordReferences(String id) async => 0;

  @override
  Future<int> countAllReferences(String id) => countPetReferences(id);

  @override
  Future<bool> deleteIfUnreferenced(String id) async {
    if (await countAllReferences(id) != 0) return false;
    return items.remove(id) != null;
  }

  @override
  Future<List<MediaAsset>> getAll() async => List.unmodifiable(items.values);

  @override
  Future<MediaAsset?> getById(String id) async => items[id];
}

class _MemoryMediaStorage implements MediaStorageService {
  final Map<String, Uint8List> items = {};

  @override
  bool get isSupported => true;

  @override
  Future<void> clearAll() async => items.clear();

  @override
  Future<void> delete(String localStorageKey) async {
    items.remove(localStorageKey);
  }

  @override
  Future<bool> exists(String localStorageKey) async =>
      items.containsKey(localStorageKey);

  @override
  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  }) async {
    final key = 'pet_media/$assetId.${photo.preferredExtension}';
    items[key] = Uint8List.fromList(photo.bytes);
    return ManagedMediaFile(
      localStorageKey: key,
      byteLength: photo.bytes.length,
    );
  }

  @override
  Future<Uint8List?> read(String localStorageKey) async =>
      items[localStorageKey];
}
