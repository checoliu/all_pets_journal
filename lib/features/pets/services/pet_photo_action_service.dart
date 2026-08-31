import '../../../models/pet.dart';
import '../media/pending_pet_photo.dart';
import '../media/pet_photo_picker.dart';
import 'pet_media_service.dart';

class PetPhotoActionService {
  PetPhotoActionService(
    this._picker,
    this._mediaService,
    this._createOperationId,
  );

  final PetPhotoPicker _picker;
  final PetMediaService _mediaService;
  final String Function(String scope) _createOperationId;

  bool get isSupported => _picker.isSupported;

  Future<PendingPetPhoto?> selectPhoto() => _picker.pickFromGallery();

  Future<PetMediaMutationResult?> selectAndReplacePhoto(Pet pet) async {
    final selected = await selectPhoto();
    if (selected == null) return null;
    return _mediaService.updatePet(
      operationId: _createOperationId('pet-photo-replace'),
      pet: pet,
      replacementPhoto: selected,
    );
  }

  Future<PetMediaMutationResult> removePhoto(Pet pet) {
    return _mediaService.updatePet(
      operationId: _createOperationId('pet-photo-remove'),
      pet: pet,
      removePhoto: true,
    );
  }
}
