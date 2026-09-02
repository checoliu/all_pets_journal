import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../models/media_asset.dart';
import '../../../models/pet_record_media.dart';
import 'record_media_repository.dart';

class DriftRecordMediaRepository implements RecordMediaRepository {
  const DriftRecordMediaRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<PetRecordMedia>> watchForRecord(String recordId) =>
      _query(recordId).watch().map(_mapRows);

  @override
  Future<List<PetRecordMedia>> listForRecord(String recordId) async =>
      _mapRows(await _query(recordId).get());

  @override
  Future<void> attachAll({
    required String recordId,
    required List<String> mediaAssetIds,
    required DateTime createdAt,
  }) async {
    if (mediaAssetIds.length > maxRecordPhotos) {
      throw const RecordPhotoLimitException();
    }
    if (mediaAssetIds.toSet().length != mediaAssetIds.length) {
      throw ArgumentError.value(mediaAssetIds, 'mediaAssetIds', '照片不能重复');
    }
    for (var index = 0; index < mediaAssetIds.length; index++) {
      await _database
          .into(_database.petRecordMediaLinks)
          .insert(
            PetRecordMediaLinksCompanion.insert(
              recordId: recordId,
              mediaAssetId: mediaAssetIds[index],
              sortOrder: index,
              createdAt: createdAt.toUtc(),
            ),
          );
    }
  }

  @override
  Future<List<String>> detachAll(String recordId) async {
    final rows = await (_database.select(
      _database.petRecordMediaLinks,
    )..where((table) => table.recordId.equals(recordId))).get();
    await (_database.delete(
      _database.petRecordMediaLinks,
    )..where((table) => table.recordId.equals(recordId))).go();
    return List.unmodifiable(rows.map((row) => row.mediaAssetId));
  }

  @override
  Future<int> countMediaReferences(String mediaAssetId) async {
    final count = _database.petRecordMediaLinks.recordId.count();
    final query = _database.selectOnly(_database.petRecordMediaLinks)
      ..addColumns([count])
      ..where(_database.petRecordMediaLinks.mediaAssetId.equals(mediaAssetId));
    return (await query.getSingle()).read(count) ?? 0;
  }

  JoinedSelectStatement<HasResultSet, dynamic> _query(String recordId) {
    final query =
        _database.select(_database.petRecordMediaLinks).join([
            innerJoin(
              _database.mediaAssets,
              _database.mediaAssets.id.equalsExp(
                _database.petRecordMediaLinks.mediaAssetId,
              ),
            ),
          ])
          ..where(_database.petRecordMediaLinks.recordId.equals(recordId))
          ..orderBy([
            OrderingTerm.asc(_database.petRecordMediaLinks.sortOrder),
            OrderingTerm.asc(_database.petRecordMediaLinks.mediaAssetId),
          ]);
    return query;
  }

  List<PetRecordMedia> _mapRows(List<TypedResult> rows) => List.unmodifiable(
    rows.map((result) {
      final relation = result.readTable(_database.petRecordMediaLinks);
      final asset = result.readTable(_database.mediaAssets);
      return PetRecordMedia(
        recordId: relation.recordId,
        asset: MediaAsset(
          id: asset.id,
          mediaType: MediaType.values.firstWhere(
            (value) => value.persistedCode == asset.mediaType,
          ),
          localStorageKey: asset.localStorageKey,
          mimeType: asset.mimeType,
          width: asset.width,
          height: asset.height,
          createdAt: asset.createdAt.toLocal(),
        ),
        sortOrder: relation.sortOrder,
        createdAt: relation.createdAt.toLocal(),
      );
    }),
  );
}
