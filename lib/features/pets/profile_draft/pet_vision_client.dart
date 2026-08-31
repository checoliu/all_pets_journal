import '../media/pending_pet_photo.dart';
import '../../../models/pet.dart';
import 'pet_profile_draft.dart';

sealed class PetVisionPhotoInput {
  const PetVisionPhotoInput();

  const factory PetVisionPhotoInput.pending(PendingPetPhoto photo) =
      PendingPetVisionPhotoInput;

  const factory PetVisionPhotoInput.stored(String mediaAssetId) =
      StoredPetVisionPhotoInput;
}

class PendingPetVisionPhotoInput extends PetVisionPhotoInput {
  const PendingPetVisionPhotoInput(this.photo);

  final PendingPetPhoto photo;
}

class StoredPetVisionPhotoInput extends PetVisionPhotoInput {
  const StoredPetVisionPhotoInput(this.mediaAssetId);

  final String mediaAssetId;
}

class PetVisionRequest {
  const PetVisionRequest({
    required this.photo,
    required this.locale,
    this.existingPetId,
  });

  final PetVisionPhotoInput photo;
  final String locale;
  final String? existingPetId;
}

class PetVisionDraftResponse {
  const PetVisionDraftResponse({
    this.speciesCandidate,
    this.breedCandidate,
    this.colorCandidate,
    this.ageStageCandidate,
    this.sexCandidate,
    this.unavailableFields = const {},
    this.warnings = const [],
  });

  final PetProfileCandidate<PetSpecies>? speciesCandidate;
  final PetProfileCandidate<String>? breedCandidate;
  final PetProfileCandidate<String>? colorCandidate;
  final PetProfileCandidate<PetAgeStage>? ageStageCandidate;
  final PetProfileCandidate<PetGender>? sexCandidate;
  final Set<PetProfileDraftField> unavailableFields;
  final List<String> warnings;

  PetProfileDraft toDraft({
    required String draftId,
    required DateTime createdAt,
    String? sourcePhotoRef,
  }) {
    return PetProfileDraft(
      id: draftId,
      sourcePhotoRef: sourcePhotoRef,
      speciesCandidate: speciesCandidate,
      breedCandidate: breedCandidate,
      colorCandidate: colorCandidate,
      ageStageCandidate: ageStageCandidate,
      sexCandidate: sexCandidate,
      status: PetProfileDraftStatus.readyForReview,
      createdAt: createdAt,
    );
  }
}

abstract interface class PetVisionClient {
  bool get isAvailable;

  Future<PetVisionDraftResponse> createDraft(PetVisionRequest request);
}

class PetVisionUnavailableException implements Exception {
  const PetVisionUnavailableException();
}

class UnavailablePetVisionClient implements PetVisionClient {
  const UnavailablePetVisionClient();

  @override
  bool get isAvailable => false;

  @override
  Future<PetVisionDraftResponse> createDraft(PetVisionRequest request) {
    throw const PetVisionUnavailableException();
  }
}
