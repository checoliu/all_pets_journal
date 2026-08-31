import 'dart:typed_data';

import 'pending_pet_photo.dart';

class ManagedMediaFile {
  const ManagedMediaFile({
    required this.localStorageKey,
    required this.byteLength,
  });

  final String localStorageKey;
  final int byteLength;
}

class MediaStorageException implements Exception {
  const MediaStorageException(this.code, this.message, [this.cause]);

  final String code;
  final String message;
  final Object? cause;

  @override
  String toString() => 'MediaStorageException($code, $message)';
}

abstract interface class MediaStorageService {
  bool get isSupported;

  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  });

  Future<Uint8List?> read(String localStorageKey);

  Future<bool> exists(String localStorageKey);

  Future<void> delete(String localStorageKey);

  Future<void> clearAll();
}
