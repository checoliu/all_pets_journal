import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'pending_pet_photo.dart';

const petPhotoMaximumDimension = 2160.0;
const petPhotoImageQuality = 88;
const petPhotoMaximumBytes = 20 * 1024 * 1024;

class PetPhotoPickerException implements Exception {
  const PetPhotoPickerException(this.message, [this.cause]);

  final String message;
  final Object? cause;
}

abstract interface class PetPhotoPicker {
  bool get isSupported;

  Future<PendingPetPhoto?> pickFromGallery();

  Future<PendingPetPhoto?> recoverLostPhoto();
}

class ImagePickerPetPhotoPicker implements PetPhotoPicker {
  ImagePickerPetPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  bool get isSupported => !kIsWeb;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async {
    if (!isSupported) {
      throw const PetPhotoPickerException('当前 Web 版本暂不支持保存本地宠物照片');
    }
    try {
      final selected = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: petPhotoMaximumDimension,
        maxHeight: petPhotoMaximumDimension,
        imageQuality: petPhotoImageQuality,
        requestFullMetadata: false,
      );
      return selected == null ? null : _fromFile(selected);
    } on PetPhotoPickerException {
      rethrow;
    } on Object catch (error) {
      throw PetPhotoPickerException('照片没有读取成功，请换一张重试', error);
    }
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async {
    if (!isSupported || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final lost = await _picker.retrieveLostData();
      if (lost.isEmpty) return null;
      if (lost.exception != null) {
        throw PetPhotoPickerException('上次选择的照片没有恢复成功', lost.exception);
      }
      final files = lost.files;
      return files == null || files.isEmpty ? null : _fromFile(files.first);
    } on PetPhotoPickerException {
      rethrow;
    } on Object catch (error) {
      throw PetPhotoPickerException('上次选择的照片没有恢复成功', error);
    }
  }

  Future<PendingPetPhoto> _fromFile(XFile file) async {
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty || bytes.length > petPhotoMaximumBytes) {
      throw const PetPhotoPickerException('照片过大或无法读取，请换一张重试');
    }
    ui.Codec? codec;
    ui.Image? image;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      image = frame.image;
      if (image.width <= 0 || image.height <= 0) {
        throw const PetPhotoPickerException('选择的文件不是可读取的图片');
      }
      return PendingPetPhoto(
        bytes: bytes,
        originalFileName: file.name,
        mimeType: file.mimeType,
        width: image.width,
        height: image.height,
      );
    } on PetPhotoPickerException {
      rethrow;
    } on Object catch (error) {
      throw PetPhotoPickerException('选择的文件不是可读取的图片', error);
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }
}
