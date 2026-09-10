import 'package:flutter/foundation.dart';

import '../../pets/media/pet_photo_picker.dart';
import '../domain/xiaowan_attachment_draft.dart';

class XiaowanAttachmentController extends ChangeNotifier {
  XiaowanAttachmentController(this._picker);

  static const maximumImageCount = maxXiaowanImageAttachments;

  final PetPhotoPicker _picker;

  final List<XiaowanAttachmentDraft> _attachments = [];
  bool _isPicking = false;
  bool _isDisposed = false;
  String? _errorMessage;

  List<XiaowanAttachmentDraft> get attachments =>
      List<XiaowanAttachmentDraft>.unmodifiable(_attachments);
  XiaowanAttachmentDraft? get attachment =>
      _attachments.isEmpty ? null : _attachments.first;
  bool get isPicking => _isPicking;
  bool get isSupported => _picker.isSupported;
  bool get canAddPhoto => _attachments.length < maximumImageCount;
  String? get errorMessage => _errorMessage;

  Future<void> pickPhoto() async {
    if (!canAddPhoto) {
      _errorMessage = '最多添加 $maximumImageCount 张照片';
      _notifyIfActive();
      return;
    }
    await _pickPhoto();
  }

  Future<void> replacePhotoAt(int index) async {
    if (index < 0 || index >= _attachments.length) return;
    await _pickPhoto(replaceIndex: index);
  }

  Future<void> _pickPhoto({int? replaceIndex}) async {
    if (_isPicking || !isSupported) return;
    _isPicking = true;
    _errorMessage = null;
    _notifyIfActive();
    try {
      final photo = await _picker.pickFromGallery();
      if (photo == null) return;
      final attachment = XiaowanAttachmentDraft(
        bytes: photo.bytes,
        originalFileName: photo.originalFileName,
        mediaType: XiaowanAttachmentMediaType.image,
        mimeType: photo.mimeType,
        width: photo.width,
        height: photo.height,
        fileSizeBytes: photo.bytes.lengthInBytes,
        source: XiaowanAttachmentSource.photoLibrary,
      );
      if (replaceIndex == null) {
        _attachments.add(attachment);
      } else {
        _attachments[replaceIndex] = attachment;
      }
    } on PetPhotoPickerException {
      _errorMessage = '这张照片暂时没能添加，再试一张吧。';
    } on Object {
      _errorMessage = '这张照片暂时没能添加，再试一张吧。';
    } finally {
      _isPicking = false;
      _notifyIfActive();
    }
  }

  void removePhotoAt(int index) {
    if (_isPicking || index < 0 || index >= _attachments.length) return;
    _attachments.removeAt(index);
    _errorMessage = null;
    _notifyIfActive();
  }

  void removePhoto() {
    if (_attachments.isEmpty) return;
    removePhotoAt(0);
  }

  void clearPhotos() {
    if (_isPicking || _attachments.isEmpty) return;
    _attachments.clear();
    _errorMessage = null;
    _notifyIfActive();
  }

  void _notifyIfActive() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
