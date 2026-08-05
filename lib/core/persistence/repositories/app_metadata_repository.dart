import '../app_database.dart';

class AppMetadataRepository {
  const AppMetadataRepository(this._database);

  final AppDatabase _database;

  Future<String?> getValue(String key) async {
    final query = _database.select(_database.appMetadataEntries)
      ..where((table) => table.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  Future<bool> getBool(String key, {bool fallback = false}) async {
    final value = await getValue(key);
    return switch (value) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
  }

  Future<void> setValue(String key, String value, {DateTime? now}) {
    final timestamp = (now ?? DateTime.now()).toUtc();
    return _database
        .into(_database.appMetadataEntries)
        .insertOnConflictUpdate(
          AppMetadataEntriesCompanion.insert(
            key: key,
            value: value,
            updatedAt: timestamp,
          ),
        );
  }

  Future<void> setBool(String key, bool value, {DateTime? now}) {
    return setValue(key, value.toString(), now: now);
  }
}
