import 'dart:typed_data';

import 'media_storage_service.dart';
import 'pending_pet_photo.dart';

MediaStorageService createMediaStorageService() =>
    const UnsupportedMediaStorageService();

class UnsupportedMediaStorageService implements MediaStorageService {
  const UnsupportedMediaStorageService();

  @override
  bool get isSupported => false;

  @override
  Future<void> clearAll() async {}

  @override
  Future<void> delete(String localStorageKey) async {}

  @override
  Future<bool> exists(String localStorageKey) async => false;

  @override
  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  }) => throw const MediaStorageException(
    'media_storage_unsupported',
    '当前平台暂不支持本地宠物照片',
  );

  @override
  Future<Uint8List?> read(String localStorageKey) async => null;
}
