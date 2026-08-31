import 'package:flutter/foundation.dart';

import '../../pets/media/pet_photo_picker.dart';
import '../domain/xiaowan_attachment_draft.dart';

class XiaowanAttachmentController extends ChangeNotifier {
  XiaowanAttachmentController(this._picker);

  final PetPhotoPicker _picker;

  XiaowanAttachmentDraft? _attachment;
  bool _isPicking = false;
  bool _isDisposed = false;
  String? _errorMessage;

  XiaowanAttachmentDraft? get attachment => _attachment;
  bool get isPicking => _isPicking;
  bool get isSupported => _picker.isSupported;
  String? get errorMessage => _errorMessage;

  Future<void> pickPhoto() async {
    if (_isPicking || !isSupported) return;
    _isPicking = true;
    _errorMessage = null;
    _notifyIfActive();
    try {
      final photo = await _picker.pickFromGallery();
      if (photo == null) return;
      _attachment = XiaowanAttachmentDraft(
        bytes: photo.bytes,
        originalFileName: photo.originalFileName,
        mediaType: XiaowanAttachmentMediaType.image,
        mimeType: photo.mimeType,
        width: photo.width,
        height: photo.height,
        fileSizeBytes: photo.bytes.lengthInBytes,
        source: XiaowanAttachmentSource.photoLibrary,
      );
    } on PetPhotoPickerException {
      _errorMessage = '这张照片暂时没能添加，再试一张吧。';
    } on Object {
      _errorMessage = '这张照片暂时没能添加，再试一张吧。';
    } finally {
      _isPicking = false;
      _notifyIfActive();
    }
  }

  void removePhoto() {
    if (_isPicking || _attachment == null) return;
    _attachment = null;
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
