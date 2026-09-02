import '../../../core/persistence/app_database.dart';
import '../../../models/media_asset.dart';
import '../../../models/pet_record.dart';
import '../../../models/pet_record_media.dart';
import '../../pets/data/media_asset_repository.dart';
import '../../pets/media/media_storage_service.dart';
import '../../pets/media/pending_pet_photo.dart';
import '../data/record_media_repository.dart';
import '../data/record_repository.dart';

class RecordMediaService {
  RecordMediaService({
    required this.database,
    required this.recordRepository,
    required this.recordMediaRepository,
    required this.mediaAssetRepository,
    required this.mediaStorage,
    required this.createMediaId,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final AppDatabase database;
  final PersistedRecordRepository recordRepository;
  final RecordMediaRepository recordMediaRepository;
  final MediaAssetRepository mediaAssetRepository;
  final MediaStorageService mediaStorage;
  final String Function() createMediaId;
  final DateTime Function() clock;

  Future<PetRecord> createRecord({
    required PetRecord record,
    List<PendingPetPhoto> photos = const [],
  }) async {
    _validatePhotos(photos);
    final existing = await recordRepository.fetchById(record.id);
    if (existing != null) return existing;

    final prepared = <_PreparedRecordMedia>[];
    try {
      for (final photo in photos) {
        prepared.add(await _prepare(photo));
      }
      return await database.transaction(() async {
        for (final item in prepared) {
          await mediaAssetRepository.create(item.asset);
        }
        final created = await recordRepository.create(record);
        await recordMediaRepository.attachAll(
          recordId: record.id,
          mediaAssetIds: [for (final item in prepared) item.asset.id],
          createdAt: clock().toUtc(),
        );
        return created;
      });
    } on Object {
      await _compensatePrepared(prepared);
      rethrow;
    }
  }

  Future<bool> deleteRecord(String recordId, {required DateTime at}) async {
    final mediaIds = await database.transaction(() async {
      final detached = await recordMediaRepository.detachAll(recordId);
      final deleted = await recordRepository.softDelete(recordId, at: at);
      if (!deleted) throw StateError('记录不存在或已删除');
      return detached;
    });
    for (final mediaId in mediaIds.toSet()) {
      await _cleanupIfUnreferenced(mediaId);
    }
    return true;
  }

  Future<_PreparedRecordMedia> _prepare(PendingPetPhoto photo) async {
    final assetId = createMediaId();
    final managed = await mediaStorage.importImage(
      assetId: assetId,
      photo: photo,
    );
    return _PreparedRecordMedia(
      MediaAsset(
        id: assetId,
        mediaType: MediaType.image,
        localStorageKey: managed.localStorageKey,
        mimeType: photo.mimeType,
        width: photo.width,
        height: photo.height,
        createdAt: clock().toUtc(),
      ),
    );
  }

  void _validatePhotos(List<PendingPetPhoto> photos) {
    if (photos.length > maxRecordPhotos) {
      throw const RecordPhotoLimitException();
    }
  }

  Future<void> _compensatePrepared(List<_PreparedRecordMedia> prepared) async {
    for (final item in prepared.reversed) {
      try {
        if (await mediaAssetRepository.countAllReferences(item.asset.id) != 0) {
          continue;
        }
      } on Object {
        continue;
      }
      try {
        await mediaStorage.delete(item.asset.localStorageKey);
      } on Object {
        continue;
      }
      try {
        await mediaAssetRepository.deleteIfUnreferenced(item.asset.id);
      } on Object {
        // 原始保存错误优先；已清理文件对应的残留元数据可由诊断流程处理。
      }
    }
  }

  Future<void> _cleanupIfUnreferenced(String mediaId) async {
    if (await mediaAssetRepository.countAllReferences(mediaId) != 0) return;
    final asset = await mediaAssetRepository.getById(mediaId);
    if (asset == null) return;
    await mediaStorage.delete(asset.localStorageKey);
    await mediaAssetRepository.deleteIfUnreferenced(mediaId);
  }
}

class _PreparedRecordMedia {
  const _PreparedRecordMedia(this.asset);

  final MediaAsset asset;
}
