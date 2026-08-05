import 'dart:async';

import 'package:drift/drift.dart';

import '../../../data/mock/mock_data.dart';
import '../../../models/pet.dart';
import '../../../models/user_preferences.dart';
import '../../persistence/app_database.dart';
import '../../persistence/database_constants.dart';
import '../../persistence/mappers/pet_row_mapper.dart';
import '../../persistence/mappers/user_preference_row_mapper.dart';
import '../repositories/app_metadata_repository.dart';

typedef BeforeExamplePetInsert = FutureOr<void> Function(int index, Pet pet);

class ExampleDataImportService {
  const ExampleDataImportService(
    this._database,
    this._petMapper,
    this._preferenceMapper,
  );

  final AppDatabase _database;
  final PetRowMapper _petMapper;
  final UserPreferenceRowMapper _preferenceMapper;

  Future<bool> importExamples({BeforeExamplePetInsert? beforeInsert}) {
    return _database.transaction(() async {
      final metadata = AppMetadataRepository(_database);
      if (await metadata.getBool(metadataExampleDataImported)) {
        return false;
      }
      final activeCount =
          await (_database.selectOnly(_database.pets)
                ..addColumns([_database.pets.id.count()])
                ..where(_database.pets.deletedAt.isNull()))
              .map((row) => row.read(_database.pets.id.count()) ?? 0)
              .getSingle();
      if (activeCount > 0) {
        return false;
      }

      final now = DateTime.now().toLocal();
      for (var index = 0; index < mockPets.length; index++) {
        final source = mockPets[index];
        await beforeInsert?.call(index, source);
        final pet = source.copyWith(
          createdAt: now,
          updatedAt: now,
          operationId: 'example-v$schemaSeedVersion-${source.id}',
        );
        await _database
            .into(_database.pets)
            .insert(
              _petMapper.toCompanion(pet, operationId: pet.operationId),
              mode: InsertMode.insertOrIgnore,
            );
      }

      final preferences = UserPreferences.defaults(
        now: now,
      ).copyWith(currentPetId: mockPets.first.id);
      await _database
          .into(_database.userPreferenceEntries)
          .insertOnConflictUpdate(_preferenceMapper.toCompanion(preferences));
      await metadata.setBool(metadataExampleDataImported, true, now: now);
      await metadata.setBool(metadataFirstLaunchCompleted, true, now: now);
      await metadata.setValue(
        metadataSchemaSeedVersion,
        schemaSeedVersion.toString(),
        now: now,
      );
      return true;
    });
  }
}
