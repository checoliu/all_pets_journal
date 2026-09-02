import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../models/media_asset.dart';
import 'media_asset_repository.dart';

class DriftMediaAssetRepository implements MediaAssetRepository {
  const DriftMediaAssetRepository(this._database);

  final AppDatabase _database;

  @override
  Future<MediaAsset> create(MediaAsset asset) async {
    await _database
        .into(_database.mediaAssets)
        .insert(
          MediaAssetsCompanion.insert(
            id: asset.id,
            mediaType: asset.mediaType.persistedCode,
            localStorageKey: asset.localStorageKey,
            mimeType: Value(asset.mimeType),
            width: Value(asset.width),
            height: Value(asset.height),
            createdAt: asset.createdAt.toUtc(),
          ),
        );
    return asset;
  }

  @override
  Future<MediaAsset?> getById(String id) async {
    final row = await (_database.select(
      _database.mediaAssets,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<List<MediaAsset>> getAll() async {
    final rows = await _database.select(_database.mediaAssets).get();
    return List.unmodifiable(rows.map(_fromRow));
  }

  @override
  Future<int> countPetReferences(String id) async {
    final count = _database.pets.id.count();
    final query = _database.selectOnly(_database.pets)
      ..addColumns([count])
      ..where(_database.pets.avatarMediaId.equals(id));
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Future<int> countRecordReferences(String id) async {
    final count = _database.petRecordMediaLinks.recordId.count();
    final query = _database.selectOnly(_database.petRecordMediaLinks)
      ..addColumns([count])
      ..where(_database.petRecordMediaLinks.mediaAssetId.equals(id));
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Future<int> countAllReferences(String id) async =>
      await countPetReferences(id) + await countRecordReferences(id);

  @override
  Future<bool> deleteIfUnreferenced(String id) {
    return _database.transaction(() async {
      if (await countAllReferences(id) != 0) return false;
      return (_database.delete(_database.mediaAssets)
            ..where((table) => table.id.equals(id)))
          .go()
          .then((count) => count == 1);
    });
  }

  MediaAsset _fromRow(MediaAssetRow row) {
    return MediaAsset(
      id: row.id,
      mediaType: MediaType.values.firstWhere(
        (value) => value.persistedCode == row.mediaType,
      ),
      localStorageKey: row.localStorageKey,
      mimeType: row.mimeType,
      width: row.width,
      height: row.height,
      createdAt: row.createdAt.toLocal(),
    );
  }
}
