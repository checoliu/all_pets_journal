import '../../features/pets/media/media_storage_service.dart';
import 'app_database.dart';
import 'database_reset_service.dart';

class LocalDataClearResult {
  const LocalDataClearResult({
    required this.databaseCleared,
    required this.mediaCleared,
  });

  final bool databaseCleared;
  final bool mediaCleared;

  bool get fullyCleared => databaseCleared && mediaCleared;
}

class LocalDataClearService {
  const LocalDataClearService(this._database, this._mediaStorage);

  final AppDatabase _database;
  final MediaStorageService _mediaStorage;

  Future<LocalDataClearResult> clear() async {
    await DatabaseResetService(_database).clearC11Data();
    try {
      await _mediaStorage.clearAll();
      return const LocalDataClearResult(
        databaseCleared: true,
        mediaCleared: true,
      );
    } on Object {
      return const LocalDataClearResult(
        databaseCleared: true,
        mediaCleared: false,
      );
    }
  }
}
