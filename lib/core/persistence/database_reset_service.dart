import 'app_database.dart';
import 'database_constants.dart';
import 'repositories/app_metadata_repository.dart';

class DatabaseResetService {
  const DatabaseResetService(this._database);

  final AppDatabase _database;

  Future<void> clearC11Data() {
    return _database.transaction(() async {
      await _database.delete(_database.careCompletions).go();
      await _database.delete(_database.careTasks).go();
      await _database.delete(_database.reminders).go();
      await _database.delete(_database.petRecordMediaLinks).go();
      await _database.delete(_database.petRecords).go();
      await _database.delete(_database.userPreferenceEntries).go();
      await _database.delete(_database.pets).go();
      await _database.delete(_database.mediaAssets).go();
      await (_database.delete(
        _database.appMetadataEntries,
      )..where((table) => table.key.equals(metadataLocalActorId))).go();
      final metadata = AppMetadataRepository(_database);
      final now = DateTime.now().toUtc();
      await metadata.setBool(metadataExampleDataImported, false, now: now);
      await metadata.setBool(metadataFirstLaunchCompleted, true, now: now);
      await metadata.setValue(
        metadataSchemaSeedVersion,
        schemaSeedVersion.toString(),
        now: now,
      );
    });
  }
}
