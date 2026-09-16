import 'dart:io';
import 'dart:typed_data';

import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/local_data_clear_service.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/features/pets/data/drift_media_asset_repository.dart';
import 'package:all_pets_journal/features/pets/data/drift_pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/media_asset_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service_io.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/pets/services/pet_media_service.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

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

Pet _pet(String id) => Pet(
  id: id,
  userId: 'user-demo',
  name: '小福',
  species: PetSpecies.cat,
  managementUnit: PetManagementUnit.individual,
  breed: '英短',
  gender: PetGender.unknown,
  currentMetric: '4.2 kg',
  avatarColorValue: 0xffffead8,
);

PendingPetPhoto _photo() => PendingPetPhoto(
  bytes: Uint8List.fromList(_onePixelPng),
  originalFileName: 'pet.png',
  mimeType: 'image/png',
  width: 1,
  height: 1,
);

void main() {
  group('managed pet media', () {
    late Directory directory;
    late AppDatabase database;
    late IoMediaStorageService storage;
    late DriftMediaAssetRepository media;
    late DriftPetRepository pets;
    late PetMediaService service;
    var sequence = 0;

    setUp(() async {
      sequence = 0;
      directory = await Directory.systemTemp.createTemp('pet-media-test-');
      database = AppDatabase(NativeDatabase.memory());
      await database.verifyOpen();
      storage = IoMediaStorageService(
        applicationSupportDirectory: () async => directory,
      );
      media = DriftMediaAssetRepository(database);
      pets = DriftPetRepository(database, const PetRowMapper());
      service = PetMediaService(
        petRepository: pets,
        mediaAssetRepository: media,
        mediaStorage: storage,
        createMediaId: () => 'media-${++sequence}',
        clock: () => DateTime.utc(2026, 8, 22, 10),
      );
    });

    tearDown(() async {
      await database.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    test(
      'valid selected image imports and survives a storage service reopen',
      () async {
        final result = await service.createPet(
          operationId: 'create-with-photo',
          pet: _pet('pet-photo'),
          photo: _photo(),
        );

        expect(result.pet.avatarMediaId, 'media-1');
        final asset = await media.getById('media-1');
        expect(asset?.mediaType, MediaType.image);
        expect(asset?.localStorageKey, 'pet_media/media-1.png');
        expect(asset!.localStorageKey, isNot(contains(directory.path)));

        final reopenedStorage = IoMediaStorageService(
          applicationSupportDirectory: () async => directory,
        );
        expect(await reopenedStorage.exists(asset.localStorageKey), isTrue);
        expect(await reopenedStorage.read(asset.localStorageKey), isNotEmpty);
      },
    );

    test('Pet without a photo saves with a null avatar reference', () async {
      final result = await service.createPet(
        operationId: 'create-no-photo',
        pet: _pet('pet-no-photo'),
      );
      expect(result.pet.avatarMediaId, isNull);
      expect(await media.getAll(), isEmpty);
    });

    test(
      'replace switches first and then removes the unreferenced old asset',
      () async {
        final created = await service.createPet(
          operationId: 'create-replace',
          pet: _pet('pet-replace'),
          photo: _photo(),
        );
        final oldKey = (await media.getById(
          created.pet.avatarMediaId!,
        ))!.localStorageKey;

        final replaced = await service.updatePet(
          operationId: 'replace-photo',
          pet: created.pet,
          replacementPhoto: _photo(),
        );

        expect(replaced.pet.avatarMediaId, 'media-2');
        expect(await media.getById('media-1'), isNull);
        expect(await storage.exists(oldKey), isFalse);
        expect(await storage.exists('pet_media/media-2.png'), isTrue);
      },
    );

    test(
      'remove clears the reference and cleans an unreferenced asset',
      () async {
        final created = await service.createPet(
          operationId: 'create-remove',
          pet: _pet('pet-remove'),
          photo: _photo(),
        );
        final removed = await service.updatePet(
          operationId: 'remove-photo',
          pet: created.pet,
          removePhoto: true,
        );
        expect(removed.pet.avatarMediaId, isNull);
        expect(await media.getAll(), isEmpty);
        expect(await storage.exists('pet_media/media-1.png'), isFalse);
      },
    );

    test('file copy failure never creates Pet or MediaAsset rows', () async {
      final failing = PetMediaService(
        petRepository: pets,
        mediaAssetRepository: media,
        mediaStorage: _FailingImportStorage(),
        createMediaId: () => 'media-fail',
      );
      await expectLater(
        failing.createPet(
          operationId: 'copy-fails',
          pet: _pet('pet-copy-fails'),
          photo: _photo(),
        ),
        throwsA(isA<MediaStorageException>()),
      );
      expect(await pets.countPets(), 0);
      expect(await media.getAll(), isEmpty);
    });

    test(
      'database failure after import compensates the managed file',
      () async {
        final failing = PetMediaService(
          petRepository: _FailingPetRepository(pets),
          mediaAssetRepository: media,
          mediaStorage: storage,
          createMediaId: () => 'media-db-fail',
        );
        await expectLater(
          failing.createPet(
            operationId: 'db-fails',
            pet: _pet('pet-db-fails'),
            photo: _photo(),
          ),
          throwsStateError,
        );
        expect(await media.getAll(), isEmpty);
        expect(await storage.exists('pet_media/media-db-fail.png'), isFalse);
      },
    );

    test(
      'uncertain Pet write preserves a file that became referenced',
      () async {
        final uncertain = PetMediaService(
          petRepository: _WriteThenThrowPetRepository(pets),
          mediaAssetRepository: media,
          mediaStorage: storage,
          createMediaId: () => 'media-uncertain-pet',
        );

        await expectLater(
          uncertain.createPet(
            operationId: 'uncertain-pet-write',
            pet: _pet('pet-uncertain'),
            photo: _photo(),
          ),
          throwsStateError,
        );

        final persisted = await pets.getPetById('pet-uncertain');
        expect(persisted?.avatarMediaId, 'media-uncertain-pet');
        expect(await media.getById('media-uncertain-pet'), isNotNull);
        expect(
          await storage.exists('pet_media/media-uncertain-pet.png'),
          isTrue,
        );
      },
    );

    test(
      'uncertain MediaAsset write compensates metadata after file cleanup',
      () async {
        final uncertain = PetMediaService(
          petRepository: pets,
          mediaAssetRepository: _WriteThenThrowMediaAssetRepository(media),
          mediaStorage: storage,
          createMediaId: () => 'media-uncertain-asset',
        );

        await expectLater(
          uncertain.createPet(
            operationId: 'uncertain-media-write',
            pet: _pet('pet-media-uncertain'),
            photo: _photo(),
          ),
          throwsStateError,
        );

        expect(await pets.countPets(), 0);
        expect(await media.getById('media-uncertain-asset'), isNull);
        expect(
          await storage.exists('pet_media/media-uncertain-asset.png'),
          isFalse,
        );
      },
    );

    test('missing and corrupt managed files are returned safely', () async {
      expect(await storage.read('pet_media/missing.png'), isNull);
      final imported = await storage.importImage(
        assetId: 'corrupt',
        photo: PendingPetPhoto(
          bytes: Uint8List.fromList([1, 2, 3]),
          originalFileName: 'bad.png',
          mimeType: 'image/png',
          width: 1,
          height: 1,
        ),
      );
      expect(await storage.read(imported.localStorageKey), [1, 2, 3]);
    });

    test(
      'reopen preserves avatar metadata when managed media is missing or corrupt',
      () async {
        await directory.delete(recursive: true);
        directory = await Directory.systemTemp.createTemp('pet-media-reopen-');
        final file = File('${directory.path}/pet-media.sqlite');
        await database.close();
        database = AppDatabase(NativeDatabase(file));
        media = DriftMediaAssetRepository(database);
        pets = DriftPetRepository(database, const PetRowMapper());
        service = PetMediaService(
          petRepository: pets,
          mediaAssetRepository: media,
          mediaStorage: IoMediaStorageService(
            applicationSupportDirectory: () async => directory,
          ),
          createMediaId: () => 'reopen-media-${++sequence}',
          clock: () => DateTime.utc(2026, 8, 22, 10),
        );

        await service.createPet(
          operationId: 'create-missing-media',
          pet: _pet('pet-missing-media'),
          photo: _photo(),
        );
        await service.createPet(
          operationId: 'create-corrupt-media',
          pet: _pet('pet-corrupt-media'),
          photo: _photo(),
        );
        final missingAsset = await media.getById('reopen-media-1');
        final corruptAsset = await media.getById('reopen-media-2');
        await File(
          '${directory.path}/${missingAsset!.localStorageKey}',
        ).delete();
        await File(
          '${directory.path}/${corruptAsset!.localStorageKey}',
        ).writeAsBytes([1, 2, 3]);
        await database.close();

        database = AppDatabase(NativeDatabase(file));
        media = DriftMediaAssetRepository(database);
        pets = DriftPetRepository(database, const PetRowMapper());
        final reopenedStorage = IoMediaStorageService(
          applicationSupportDirectory: () async => directory,
        );

        expect(
          (await pets.getPetById('pet-missing-media'))?.avatarMediaId,
          'reopen-media-1',
        );
        expect(
          (await pets.getPetById('pet-corrupt-media'))?.avatarMediaId,
          'reopen-media-2',
        );
        expect(await media.getById('reopen-media-1'), isNotNull);
        expect(await media.getById('reopen-media-2'), isNotNull);
        expect(
          await reopenedStorage.read(missingAsset.localStorageKey),
          isNull,
        );
        expect(await reopenedStorage.read(corruptAsset.localStorageKey), [
          1,
          2,
          3,
        ]);
      },
    );

    test('soft delete preserves avatar metadata and managed bytes', () async {
      final created = await service.createPet(
        operationId: 'create-soft-delete',
        pet: _pet('pet-soft-delete'),
        photo: _photo(),
      );
      await pets.deletePet(operationId: 'soft-delete', id: created.pet.id);
      expect(await media.getById('media-1'), isNotNull);
      expect(await storage.exists('pet_media/media-1.png'), isTrue);
    });

    test('clear local data removes database rows and managed media', () async {
      await service.createPet(
        operationId: 'create-before-clear',
        pet: _pet('pet-clear'),
        photo: _photo(),
      );

      final result = await LocalDataClearService(database, storage).clear();

      expect(result.fullyCleared, isTrue);
      expect(await pets.countPets(), 0);
      expect(await media.getAll(), isEmpty);
      expect(await storage.exists('pet_media/media-1.png'), isFalse);
    });

    test('clear local data reports managed media cleanup failure', () async {
      await service.createPet(
        operationId: 'create-before-failed-clear',
        pet: _pet('pet-failed-clear'),
        photo: _photo(),
      );
      final failingStorage = _FailingClearStorage(storage);

      final result = await LocalDataClearService(
        database,
        failingStorage,
      ).clear();

      expect(failingStorage.clearCalls, 1);
      expect(result.databaseCleared, isTrue);
      expect(result.mediaCleared, isFalse);
      expect(result.fullyCleared, isFalse);
      expect(await pets.countPets(), 0);
      expect(await media.getAll(), isEmpty);
      expect(await storage.exists('pet_media/media-1.png'), isTrue);
    });
  });
}

class _FailingImportStorage implements MediaStorageService {
  @override
  bool get isSupported => true;

  @override
  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  }) => throw const MediaStorageException('copy_failed', '无法复制照片');

  @override
  Future<void> clearAll() async {}

  @override
  Future<void> delete(String localStorageKey) async {}

  @override
  Future<bool> exists(String localStorageKey) async => false;

  @override
  Future<Uint8List?> read(String localStorageKey) async => null;
}

class _FailingClearStorage implements MediaStorageService {
  _FailingClearStorage(this.delegate);

  final MediaStorageService delegate;
  int clearCalls = 0;

  @override
  bool get isSupported => delegate.isSupported;

  @override
  Future<void> clearAll() async {
    clearCalls += 1;
    throw const MediaStorageException('clear_failed', '无法清理本地照片');
  }

  @override
  Future<void> delete(String localStorageKey) =>
      delegate.delete(localStorageKey);

  @override
  Future<bool> exists(String localStorageKey) =>
      delegate.exists(localStorageKey);

  @override
  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  }) => delegate.importImage(assetId: assetId, photo: photo);

  @override
  Future<Uint8List?> read(String localStorageKey) =>
      delegate.read(localStorageKey);
}

class _FailingPetRepository implements PetRepository {
  _FailingPetRepository(this.delegate);

  final PetRepository delegate;

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) {
    throw StateError('database write failed');
  }

  @override
  Future<int> countPets() => delegate.countPets();

  @override
  Future<void> deletePet({required String operationId, required String id}) =>
      delegate.deletePet(operationId: operationId, id: id);

  @override
  Future<List<Pet>> getAllPets() => delegate.getAllPets();

  @override
  Future<Pet?> getPetById(String id) => delegate.getPetById(id);

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) =>
      delegate.updatePet(operationId: operationId, pet: pet);

  @override
  Stream<List<Pet>> watchAllPets() => delegate.watchAllPets();
}

class _WriteThenThrowPetRepository implements PetRepository {
  _WriteThenThrowPetRepository(this.delegate);

  final PetRepository delegate;

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) async {
    await delegate.createPet(operationId: operationId, pet: pet);
    throw StateError('database acknowledgement failed');
  }

  @override
  Future<int> countPets() => delegate.countPets();

  @override
  Future<void> deletePet({required String operationId, required String id}) =>
      delegate.deletePet(operationId: operationId, id: id);

  @override
  Future<List<Pet>> getAllPets() => delegate.getAllPets();

  @override
  Future<Pet?> getPetById(String id) => delegate.getPetById(id);

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) =>
      delegate.updatePet(operationId: operationId, pet: pet);

  @override
  Stream<List<Pet>> watchAllPets() => delegate.watchAllPets();
}

class _WriteThenThrowMediaAssetRepository implements MediaAssetRepository {
  _WriteThenThrowMediaAssetRepository(this.delegate);

  final MediaAssetRepository delegate;

  @override
  Future<MediaAsset> create(MediaAsset asset) async {
    await delegate.create(asset);
    throw StateError('media metadata acknowledgement failed');
  }

  @override
  Future<int> countPetReferences(String id) => delegate.countPetReferences(id);

  @override
  Future<int> countRecordReferences(String id) =>
      delegate.countRecordReferences(id);

  @override
  Future<int> countAllReferences(String id) => delegate.countAllReferences(id);

  @override
  Future<bool> deleteIfUnreferenced(String id) =>
      delegate.deleteIfUnreferenced(id);

  @override
  Future<List<MediaAsset>> getAll() => delegate.getAll();

  @override
  Future<MediaAsset?> getById(String id) => delegate.getById(id);
}
