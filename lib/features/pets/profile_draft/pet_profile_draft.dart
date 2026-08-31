import '../../../models/pet.dart';
import '../../../models/weight_unit.dart';

enum PetProfileDraftStatus {
  idle,
  photoSelected,
  analyzing,
  readyForReview,
  confirmed,
  failed,
  unavailable,
}

enum PetProfileDraftConfidence { high, medium, low, unknown }

extension PetProfileDraftConfidenceX on PetProfileDraftConfidence {
  String get label => switch (this) {
    PetProfileDraftConfidence.high => '较确定',
    PetProfileDraftConfidence.medium => '可能',
    PetProfileDraftConfidence.low => '不确定',
    PetProfileDraftConfidence.unknown => '无法判断',
  };
}

enum PetAgeStage { juvenile, young, adult, senior, unknown }

extension PetAgeStageX on PetAgeStage {
  String get label => switch (this) {
    PetAgeStage.juvenile => '幼年',
    PetAgeStage.young => '青年',
    PetAgeStage.adult => '成年',
    PetAgeStage.senior => '老年',
    PetAgeStage.unknown => '无法可靠判断',
  };
}

enum PetProfileDraftField {
  name,
  species,
  breed,
  color,
  ageStage,
  sex,
  birthDate,
  weight,
}

class PetProfileCandidate<T> {
  const PetProfileCandidate({
    required this.value,
    required this.confidence,
    this.note,
  });

  final T? value;
  final PetProfileDraftConfidence confidence;
  final String? note;

  bool get hasValue => value != null;
}

class PetProfileDraft {
  const PetProfileDraft({
    required this.id,
    required this.status,
    required this.createdAt,
    this.sourcePhotoRef,
    this.speciesCandidate,
    this.breedCandidate,
    this.colorCandidate,
    this.ageStageCandidate,
    this.sexCandidate,
    this.name,
    this.birthDate,
    this.weightValue,
    this.weightUnit,
    this.userEditedFields = const {},
  });

  final String id;
  final String? sourcePhotoRef;
  final PetProfileCandidate<PetSpecies>? speciesCandidate;
  final PetProfileCandidate<String>? breedCandidate;
  final PetProfileCandidate<String>? colorCandidate;
  final PetProfileCandidate<PetAgeStage>? ageStageCandidate;
  final PetProfileCandidate<PetGender>? sexCandidate;
  final String? name;
  final DateTime? birthDate;
  final double? weightValue;
  final WeightUnit? weightUnit;
  final Set<PetProfileDraftField> userEditedFields;
  final PetProfileDraftStatus status;
  final DateTime createdAt;

  PetProfileDraft confirm({required bool humanConfirmed}) {
    if (!humanConfirmed || status != PetProfileDraftStatus.readyForReview) {
      throw StateError('PetProfileDraft requires explicit human review.');
    }
    return copyWith(status: PetProfileDraftStatus.confirmed);
  }

  PetProfileDraft copyWith({
    PetProfileDraftStatus? status,
    Set<PetProfileDraftField>? userEditedFields,
  }) {
    return PetProfileDraft(
      id: id,
      sourcePhotoRef: sourcePhotoRef,
      speciesCandidate: speciesCandidate,
      breedCandidate: breedCandidate,
      colorCandidate: colorCandidate,
      ageStageCandidate: ageStageCandidate,
      sexCandidate: sexCandidate,
      name: name,
      birthDate: birthDate,
      weightValue: weightValue,
      weightUnit: weightUnit,
      userEditedFields: userEditedFields ?? this.userEditedFields,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
