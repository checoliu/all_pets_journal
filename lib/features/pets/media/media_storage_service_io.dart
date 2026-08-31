import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../../core/persistence/database_constants.dart';
import 'media_storage_service.dart';
import 'pending_pet_photo.dart';

typedef ApplicationSupportDirectoryResolver = Future<Directory> Function();

MediaStorageService createMediaStorageService() => IoMediaStorageService();

class IoMediaStorageService implements MediaStorageService {
  IoMediaStorageService({
    ApplicationSupportDirectoryResolver? applicationSupportDirectory,
  }) : _applicationSupportDirectory =
           applicationSupportDirectory ?? getApplicationSupportDirectory;

  final ApplicationSupportDirectoryResolver _applicationSupportDirectory;

  @override
  bool get isSupported => true;

  @override
  Future<ManagedMediaFile> importImage({
    required String assetId,
    required PendingPetPhoto photo,
  }) async {
    if (photo.bytes.isEmpty || photo.width <= 0 || photo.height <= 0) {
      throw const MediaStorageException('invalid_image', '选择的照片无法读取，请换一张重试');
    }
    final safeId = _safeAssetId(assetId);
    final extension = photo.preferredExtension;
    final key = '$managedPetMediaDirectoryName/$safeId.$extension';
    final target = await _fileForKey(key, createDirectory: true);
    final temporary = File('${target.path}.tmp');
    try {
      if (await temporary.exists()) await temporary.delete();
      await temporary.writeAsBytes(photo.bytes, flush: true);
      if (await target.exists()) {
        throw const MediaStorageException(
          'media_already_exists',
          '照片标识发生冲突，请重试',
        );
      }
      await temporary.rename(target.path);
      return ManagedMediaFile(
        localStorageKey: key,
        byteLength: photo.bytes.length,
      );
    } on MediaStorageException {
      rethrow;
    } on Object catch (error) {
      if (await temporary.exists()) {
        try {
          await temporary.delete();
        } on Object {
          // 临时文件清理失败不会覆盖原始导入错误。
        }
      }
      throw MediaStorageException('media_copy_failed', '照片没有保存成功', error);
    }
  }

  @override
  Future<Uint8List?> read(String localStorageKey) async {
    try {
      final file = await _fileForKey(localStorageKey);
      if (!await file.exists()) return null;
      return file.readAsBytes();
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> exists(String localStorageKey) async {
    try {
      return (await _fileForKey(localStorageKey)).exists();
    } on Object {
      return false;
    }
  }

  @override
  Future<void> delete(String localStorageKey) async {
    final file = await _fileForKey(localStorageKey);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> clearAll() async {
    final root = await _applicationSupportDirectory();
    final directory = Directory(
      '${root.path}${Platform.pathSeparator}$managedPetMediaDirectoryName',
    );
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  Future<File> _fileForKey(
    String localStorageKey, {
    bool createDirectory = false,
  }) async {
    if (!RegExp(
      r'^pet_media/[A-Za-z0-9_-]+\.(jpg|png|webp|heic|heif)$',
    ).hasMatch(localStorageKey)) {
      throw const MediaStorageException('invalid_storage_key', '照片存储标识无效');
    }
    final root = await _applicationSupportDirectory();
    final mediaDirectory = Directory(
      '${root.path}${Platform.pathSeparator}$managedPetMediaDirectoryName',
    );
    if (createDirectory && !await mediaDirectory.exists()) {
      await mediaDirectory.create(recursive: true);
    }
    final fileName = localStorageKey.split('/').last;
    return File('${mediaDirectory.path}${Platform.pathSeparator}$fileName');
  }

  String _safeAssetId(String value) {
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value)) {
      throw const MediaStorageException('invalid_asset_id', '照片标识无效');
    }
    return value;
  }
}
