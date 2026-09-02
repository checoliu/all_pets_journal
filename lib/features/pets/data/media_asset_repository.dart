import '../../../models/media_asset.dart';

abstract interface class MediaAssetRepository {
  Future<MediaAsset> create(MediaAsset asset);

  Future<MediaAsset?> getById(String id);

  Future<List<MediaAsset>> getAll();

  Future<int> countPetReferences(String id);

  Future<int> countRecordReferences(String id);

  Future<int> countAllReferences(String id);

  Future<bool> deleteIfUnreferenced(String id);
}
