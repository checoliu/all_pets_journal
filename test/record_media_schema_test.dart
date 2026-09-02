import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/database_constants.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_record_row_mapper.dart';
import 'package:all_pets_journal/core/persistence/mappers/pet_row_mapper.dart';
import 'package:all_pets_journal/models/media_asset.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'fresh v4 database enforces record media identity and ordering',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await database.verifyOpen();

      expect(appDatabaseSchemaVersion, 4);
      expect(await _tableExists(database, 'pet_record_media'), isTrue);
      await _insertPetAndRecord(database);
      await _insertMedia(database, 'media-a');
      await _insertMedia(database, 'media-b');

      await database
          .into(database.petRecordMediaLinks)
          .insert(
            PetRecordMediaLinksCompanion.insert(
              recordId: 'record-1',
              mediaAssetId: 'media-a',
              sortOrder: 0,
              createdAt: DateTime.utc(2026, 9, 2, 8),
            ),
          );

      await expectLater(
        database
            .into(database.petRecordMediaLinks)
            .insert(
              PetRecordMediaLinksCompanion.insert(
                recordId: 'record-1',
                mediaAssetId: 'media-a',
                sortOrder: 1,
                createdAt: DateTime.utc(2026, 9, 2, 8),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        database
            .into(database.petRecordMediaLinks)
            .insert(
              PetRecordMediaLinksCompanion.insert(
                recordId: 'record-1',
                mediaAssetId: 'media-b',
                sortOrder: 0,
                createdAt: DateTime.utc(2026, 9, 2, 8),
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      final indexes = await database
          .customSelect("PRAGMA index_list('pet_record_media')")
          .get();
      expect(
        indexes.map((row) => row.read<String>('name')),
        containsAll([
          'pet_record_media_record_order_unique_idx',
          'pet_record_media_media_reference_idx',
        ]),
      );
    },
  );
}

Future<bool> _tableExists(AppDatabase database, String name) async {
  return await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
            variables: [Variable(name)],
          )
          .getSingleOrNull() !=
      null;
}

Future<void> _insertPetAndRecord(AppDatabase database) async {
  const petMapper = PetRowMapper();
  const recordMapper = PetRecordRowMapper();
  final now = DateTime.utc(2026, 9, 2, 8);
  final pet = Pet(
    id: 'pet-1',
    userId: 'user-demo',
    name: '小福',
    species: PetSpecies.cat,
    managementUnit: PetManagementUnit.individual,
    breed: '',
    gender: PetGender.unknown,
    currentMetric: '4.2 kg',
    avatarColorValue: 0xffffead8,
    operationId: 'create-pet-1',
    createdAt: now,
    updatedAt: now,
  );
  await database
      .into(database.pets)
      .insert(petMapper.toCompanion(pet, operationId: 'create-pet-1'));
  await database
      .into(database.petRecords)
      .insert(
        recordMapper.toCompanion(
          PetRecord(
            id: 'record-1',
            petId: pet.id,
            type: PetRecordType.dailyNote,
            title: '今天很好',
            occurredAt: now,
          ),
        ),
      );
}

Future<void> _insertMedia(AppDatabase database, String id) {
  return database
      .into(database.mediaAssets)
      .insert(
        MediaAssetsCompanion.insert(
          id: id,
          mediaType: MediaType.image.persistedCode,
          localStorageKey: 'pet_media/$id.png',
          createdAt: DateTime.utc(2026, 9, 2, 8),
        ),
      );
}
