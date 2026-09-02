import '../../../models/pet_record_media.dart';

abstract interface class RecordMediaRepository {
  Stream<List<PetRecordMedia>> watchForRecord(String recordId);

  Future<List<PetRecordMedia>> listForRecord(String recordId);

  Future<void> attachAll({
    required String recordId,
    required List<String> mediaAssetIds,
    required DateTime createdAt,
  });

  Future<List<String>> detachAll(String recordId);

  Future<int> countMediaReferences(String mediaAssetId);
}
