import 'media_asset.dart';

const maxRecordPhotos = 9;

class PetRecordMedia {
  const PetRecordMedia({
    required this.recordId,
    required this.asset,
    required this.sortOrder,
    required this.createdAt,
  });

  final String recordId;
  final MediaAsset asset;
  final int sortOrder;
  final DateTime createdAt;
}

class RecordPhotoLimitException implements Exception {
  const RecordPhotoLimitException();

  @override
  String toString() => '最多添加 $maxRecordPhotos 张照片';
}
