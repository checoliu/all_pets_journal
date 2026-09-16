import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/database_reset_service.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/pets/data/drift_media_asset_repository.dart';
import 'package:all_pets_journal/features/pets/data/drift_pet_repository.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service_io.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/records/data/drift_record_media_repository.dart';
import 'package:all_pets_journal/features/records/data/drift_record_repository.dart';
import 'package:all_pets_journal/features/records/data/record_media_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/records/services/record_media_service.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_record_media.dart';
import 'package:all_pets_journal/models/weight_unit.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2025, 9, 2, 10);

void main() {
  group('PetRecord media persistence', () {
    late Directory directory;
    late AppDatabase database;
    late IoMediaStorageService storage;
    late DriftMediaAssetRepository assets;
    late DriftRecordMediaRepository media;
    late DriftRecordRepository records;
    late RecordMediaService service;
    var sequence = 0;

    setUp(() async {
      sequence = 0;
      directory = await Directory.systemTemp.createTemp('record-media-');
      database = AppDatabase(NativeDatabase.memory());
      await database.verifyOpen();
      storage = IoMediaStorageService(
        applicationSupportDirectory: () async => directory,
      );
      assets = DriftMediaAssetRepository(database);
      media = DriftRecordMediaRepository(database);
      records = DriftRecordRepository(database, const PetRecordRowMapper());
      service = RecordMediaService(
        database: database,
        recordRepository: records,
        recordMediaRepository: media,
        mediaAssetRepository: assets,
        mediaStorage: storage,
        createMediaId: () => 'record-media-${++sequence}',
        clock: () => _now,
      );
      await _insertPet(database);
    });

    tearDown(() async {
      await database.close();
      if (await directory.exists()) await directory.delete(recursive: true);
    });

    test(
      'creates records with zero, one and ordered multiple photos',
      () async {
        await service.createRecord(record: _record('record-0'));
        expect(await _count(database, 'pet_records'), 1);
        expect(
          (await records.fetchById('record-0'))?.petId,
          'pet-record-media',
        );
        await service.createRecord(
          record: _record('record-1'),
          photos: [_photo(1)],
        );
        await service.createRecord(
          record: _record('record-3'),
          photos: [_photo(2), _photo(3), _photo(4)],
        );

        expect(await media.listForRecord('record-0'), isEmpty);
        expect(
          (await media.listForRecord('record-1')).single.asset.id,
          'record-media-1',
        );
        final ordered = await media.listForRecord('record-3');
        expect(ordered.map((item) => item.sortOrder), [0, 1, 2]);
        expect(ordered.map((item) => item.asset.id), [
          'record-media-2',
          'record-media-3',
          'record-media-4',
        ]);
      },
    );

    test('allows nine photos and rejects the tenth before import', () async {
      await service.createRecord(
        record: _record('record-nine'),
        photos: [for (var index = 0; index < 9; index++) _photo(index)],
      );
      expect(await media.listForRecord('record-nine'), hasLength(9));

      await expectLater(
        service.createRecord(
          record: _record('record-ten'),
          photos: [for (var index = 0; index < 10; index++) _photo(index)],
        ),
        throwsA(isA<RecordPhotoLimitException>()),
      );
      expect(await records.fetchById('record-ten'), isNull);
      expect(sequence, 9);
    });

    test(
      'transaction failure compensates only newly imported unreferenced files',
      () async {
        final retained = await storage.importImage(
          assetId: 'retained-record-media',
          photo: _photo(99),
        );
        await assets.create(
          MediaAsset(
            id: 'retained-record-media',
            mediaType: MediaType.image,
            localStorageKey: retained.localStorageKey,
            createdAt: _now,
          ),
        );
        await records.create(_record('record-retained-media'));
        await media.attachAll(
          recordId: 'record-retained-media',
          mediaAssetIds: const ['retained-record-media'],
          createdAt: _now,
        );
        final failing = RecordMediaService(
          database: database,
          recordRepository: records,
          recordMediaRepository: _FailingAttachRepository(media),
          mediaAssetRepository: assets,
          mediaStorage: storage,
          createMediaId: () => 'record-media-fail',
        );

        await expectLater(
          failing.createRecord(
            record: _record('record-fail'),
            photos: [_photo(1)],
          ),
          throwsStateError,
        );

        expect(await records.fetchById('record-fail'), isNull);
        expect(await assets.getById('record-media-fail'), isNull);
        expect(
          await storage.exists('pet_media/record-media-fail.png'),
          isFalse,
        );
        expect(await records.fetchById('record-retained-media'), isNotNull);
        expect(await assets.getById('retained-record-media'), isNotNull);
        expect(
          await media.listForRecord('record-retained-media'),
          hasLength(1),
        );
        expect(await storage.exists(retained.localStorageKey), isTrue);
      },
    );

    test('record-only media is removed with the record', () async {
      await service.createRecord(
        record: _record('record-delete'),
        photos: [_photo(1)],
      );
      final item = (await media.listForRecord('record-delete')).single;

      await service.deleteRecord('record-delete', at: _now);

      expect(await media.listForRecord('record-delete'), isEmpty);
      expect(await assets.getById(item.asset.id), isNull);
      expect(await storage.exists(item.asset.localStorageKey), isFalse);
    });

    test(
      'shared avatar reference retains media after record deletion',
      () async {
        final managed = await storage.importImage(
          assetId: 'shared-avatar',
          photo: _photo(1),
        );
        await assets.create(
          MediaAsset(
            id: 'shared-avatar',
            mediaType: MediaType.image,
            localStorageKey: managed.localStorageKey,
            createdAt: _now,
          ),
        );
        await (database.update(database.pets)
              ..where((table) => table.id.equals('pet-record-media')))
            .write(const PetsCompanion(avatarMediaId: Value('shared-avatar')));
        await records.create(_record('record-shared-avatar'));
        await media.attachAll(
          recordId: 'record-shared-avatar',
          mediaAssetIds: const ['shared-avatar'],
          createdAt: _now,
        );

        await service.deleteRecord('record-shared-avatar', at: _now);

        expect(await assets.getById('shared-avatar'), isNotNull);
        expect(await storage.exists(managed.localStorageKey), isTrue);
      },
    );

    test(
      'media shared by two records is cleaned after the last reference',
      () async {
        final managed = await storage.importImage(
          assetId: 'shared-records',
          photo: _photo(1),
        );
        await assets.create(
          MediaAsset(
            id: 'shared-records',
            mediaType: MediaType.image,
            localStorageKey: managed.localStorageKey,
            createdAt: _now,
          ),
        );
        for (final id in ['record-shared-a', 'record-shared-b']) {
          await records.create(_record(id));
          await media.attachAll(
            recordId: id,
            mediaAssetIds: const ['shared-records'],
            createdAt: _now,
          );
        }

        await service.deleteRecord('record-shared-a', at: _now);
        expect(await assets.getById('shared-records'), isNotNull);
        expect(await storage.exists(managed.localStorageKey), isTrue);

        await service.deleteRecord('record-shared-b', at: _now);
        expect(await assets.getById('shared-records'), isNull);
        expect(await storage.exists(managed.localStorageKey), isFalse);
      },
    );

    test('database reset clears record-media relations', () async {
      await service.createRecord(
        record: _record('record-reset'),
        photos: [_photo(1)],
      );
      expect(await media.listForRecord('record-reset'), hasLength(1));

      await DatabaseResetService(database).clearC11Data();

      expect(await _count(database, 'pet_record_media'), 0);
      expect(await _count(database, 'media_assets'), 0);
    });

    test('soft-deleting a Pet preserves its historical record media', () async {
      await service.createRecord(
        record: _record('record-pet-delete'),
        photos: [_photo(1)],
      );
      final item = (await media.listForRecord('record-pet-delete')).single;

      await DriftPetRepository(
        database,
        const PetRowMapper(),
      ).deletePet(operationId: 'delete-pet', id: 'pet-record-media');

      expect(await media.listForRecord('record-pet-delete'), hasLength(1));
      expect(await assets.getById(item.asset.id), isNotNull);
      expect(await storage.exists(item.asset.localStorageKey), isTrue);
    });

    test(
      'RecordListNotifier saves selected photos through the transaction service',
      () async {
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            mediaStorageServiceProvider.overrideWithValue(storage),
          ],
        );
        addTearDown(container.dispose);

        final created = await container
            .read(recordListProvider.notifier)
            .create(
              operationId: 'provider-photo-save',
              petId: 'pet-record-media',
              type: PetRecordType.dailyNote,
              title: '带照片的日常',
              content: '',
              occurredAt: _now.toLocal(),
              photos: [_photo(1), _photo(2)],
            );

        expect(created, isNotNull);
        final persisted = await container
            .read(recordMediaRepositoryProvider)
            .listForRecord(created!.id);
        expect(persisted, hasLength(2));
        expect(persisted.map((item) => item.sortOrder), [0, 1]);
      },
    );
  });

  test(
    'file database reopen keeps owning one-photo and multi-photo records with ordered media',
    () async {
      final directory = await Directory.systemTemp.createTemp('record-reopen-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/record.sqlite');
      final storage = IoMediaStorageService(
        applicationSupportDirectory: () async => directory,
      );
      var database = AppDatabase(NativeDatabase(file));
      await database.verifyOpen();
      await _insertPet(database);
      var media = DriftRecordMediaRepository(database);
      var service = _service(database, media, storage);
      await service.createRecord(
        record: _record('record-reopen-one'),
        photos: [_photo(1)],
      );
      await service.createRecord(
        record: _record('record-reopen-many'),
        photos: [_photo(2), _photo(3)],
      );
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      addTearDown(database.close);
      await database.verifyOpen();
      media = DriftRecordMediaRepository(database);
      final records = DriftRecordRepository(
        database,
        const PetRecordRowMapper(),
      );
      final reopenedOne = await records.fetchById('record-reopen-one');
      final reopenedMany = await records.fetchById('record-reopen-many');
      final onePhoto = await media.listForRecord('record-reopen-one');
      final multiplePhotos = await media.listForRecord('record-reopen-many');

      expect(reopenedOne?.petId, 'pet-record-media');
      expect(reopenedOne?.title, '今天的记录');
      expect(reopenedOne?.occurredAt, _now.toLocal());
      expect(reopenedMany?.petId, 'pet-record-media');
      expect(reopenedMany?.title, '今天的记录');
      expect(reopenedMany?.occurredAt, _now.toLocal());
      expect(onePhoto, hasLength(1));
      expect(onePhoto.single.sortOrder, 0);
      expect(multiplePhotos, hasLength(2));
      expect(multiplePhotos.map((item) => item.sortOrder), [0, 1]);
      for (final item in [...onePhoto, ...multiplePhotos]) {
        expect(item.asset.localStorageKey, isNot(contains(directory.path)));
        expect(await storage.exists(item.asset.localStorageKey), isTrue);
      }
    },
  );

  test(
    'production record graph restores custom and weight records with media in the current-pet projection',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'record-provider-reopen-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/record.sqlite');
      final storage = IoMediaStorageService(
        applicationSupportDirectory: () async => directory,
      );
      var database = AppDatabase(NativeDatabase(file));
      await database.verifyOpen();
      await _insertPet(database);
      await _insertPet(database, id: 'pet-record-media-other');
      final creator = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          mediaStorageServiceProvider.overrideWithValue(storage),
        ],
      );
      try {
        await creator
            .read(userPreferenceRepositoryProvider)
            .updateCurrentPetId('pet-record-media');
        final custom = await creator
            .read(recordListProvider.notifier)
            .create(
              operationId: 'provider-reopen-custom',
              petId: 'pet-record-media',
              type: PetRecordType.custom,
              customTypeName: '剪指甲',
              title: '修剪完成',
              content: '指甲边缘平整',
              occurredAt: DateTime(2025, 8, 6, 9, 15),
              photos: [_photo(1), _photo(2)],
            );
        final weight = await creator
            .read(recordListProvider.notifier)
            .create(
              operationId: 'provider-reopen-weight',
              petId: 'pet-record-media',
              type: PetRecordType.weight,
              title: '本周体重',
              content: '状态稳定',
              occurredAt: DateTime(2025, 8, 6, 8, 45),
              weightValue: 4.2,
              weightUnit: WeightUnit.kg,
            );

        expect(custom, isNotNull);
        expect(weight, isNotNull);
      } finally {
        creator.dispose();
        await database.close();
      }

      database = AppDatabase(NativeDatabase(file));
      await database.verifyOpen();
      final reopened = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          mediaStorageServiceProvider.overrideWithValue(storage),
        ],
      );
      try {
        final projection = await _waitForCurrentPetRecords(reopened, length: 2);
        final restoredCustom = projection.singleWhere(
          (record) => record.id == 'record-local-provider-reopen-custom',
        );
        final restoredWeight = projection.singleWhere(
          (record) => record.id == 'record-local-provider-reopen-weight',
        );

        expect(restoredCustom.petId, 'pet-record-media');
        expect(restoredCustom.title, '修剪完成');
        expect(restoredCustom.content, '指甲边缘平整');
        expect(restoredCustom.occurredAt, DateTime(2025, 8, 6, 9, 15));
        expect(restoredCustom.displayTypeLabel, '剪指甲');
        expect(restoredWeight.petId, 'pet-record-media');
        expect(restoredWeight.title, '本周体重');
        expect(restoredWeight.content, '状态稳定');
        expect(restoredWeight.occurredAt, DateTime(2025, 8, 6, 8, 45));
        expect(restoredWeight.weightValue, 4.2);
        expect(restoredWeight.weightUnit, WeightUnit.kg);
        expect(restoredWeight.valueLabel, '4.2 kg');
        expect(projection.map((record) => record.id), [
          restoredCustom.id,
          restoredWeight.id,
        ]);

        final media = await reopened
            .read(recordMediaRepositoryProvider)
            .listForRecord(restoredCustom.id);
        expect(media, hasLength(2));
        expect(media.map((item) => item.sortOrder), [0, 1]);
        expect(media.map((item) => item.asset.id).toSet(), hasLength(2));

        final emptyProjection = Completer<void>();
        final subscription = reopened.listen(currentPetRecordsProvider, (
          _,
          records,
        ) {
          if (records.isEmpty && !emptyProjection.isCompleted) {
            emptyProjection.complete();
          }
        });
        try {
          await reopened
              .read(userPreferenceRepositoryProvider)
              .updateCurrentPetId('pet-record-media-other');
          await emptyProjection.future.timeout(const Duration(seconds: 2));
        } finally {
          subscription.close();
        }
      } finally {
        reopened.dispose();
        await database.close();
      }
    },
  );
}

RecordMediaService _service(
  AppDatabase database,
  DriftRecordMediaRepository media,
  IoMediaStorageService storage,
) {
  var sequence = 0;
  return RecordMediaService(
    database: database,
    recordRepository: DriftRecordRepository(
      database,
      const PetRecordRowMapper(),
    ),
    recordMediaRepository: media,
    mediaAssetRepository: DriftMediaAssetRepository(database),
    mediaStorage: storage,
    createMediaId: () => 'reopen-media-${++sequence}',
    clock: () => _now,
  );
}

Future<void> _insertPet(
  AppDatabase database, {
  String id = 'pet-record-media',
}) async {
  await DriftPetRepository(database, const PetRowMapper()).createPet(
    operationId: 'create-$id',
    pet: Pet(
      id: id,
      userId: 'user-demo',
      name: '小福',
      species: PetSpecies.cat,
      managementUnit: PetManagementUnit.individual,
      breed: '英短',
      gender: PetGender.unknown,
      currentMetric: '4.2 kg',
      avatarColorValue: 0xffffead8,
    ),
  );
}

PetRecord _record(String id) => PetRecord(
  id: id,
  petId: 'pet-record-media',
  type: PetRecordType.dailyNote,
  title: '今天的记录',
  occurredAt: _now.toLocal(),
);

PendingPetPhoto _photo(int seed) => PendingPetPhoto(
  bytes: Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, seed]),
  originalFileName: 'record-$seed.png',
  mimeType: 'image/png',
  width: 1,
  height: 1,
);

Future<int> _count(AppDatabase database, String table) async =>
    (await database
            .customSelect('SELECT COUNT(*) AS value FROM $table')
            .getSingle())
        .read<int>('value');

Future<List<PetRecord>> _waitForCurrentPetRecords(
  ProviderContainer container, {
  required int length,
}) async {
  final ready = Completer<List<PetRecord>>();
  final subscription = container.listen(currentPetRecordsProvider, (
    _,
    records,
  ) {
    if (records.length == length && !ready.isCompleted) {
      ready.complete(records);
    }
  }, fireImmediately: true);
  try {
    return await ready.future.timeout(const Duration(seconds: 2));
  } finally {
    subscription.close();
  }
}

class _FailingAttachRepository implements RecordMediaRepository {
  const _FailingAttachRepository(this.delegate);

  final RecordMediaRepository delegate;

  @override
  Future<void> attachAll({
    required String recordId,
    required List<String> mediaAssetIds,
    required DateTime createdAt,
  }) => throw StateError('relation write failed');

  @override
  Future<int> countMediaReferences(String mediaAssetId) =>
      delegate.countMediaReferences(mediaAssetId);

  @override
  Future<List<String>> detachAll(String recordId) =>
      delegate.detachAll(recordId);

  @override
  Future<List<PetRecordMedia>> listForRecord(String recordId) =>
      delegate.listForRecord(recordId);

  @override
  Stream<List<PetRecordMedia>> watchForRecord(String recordId) =>
      delegate.watchForRecord(recordId);
}
