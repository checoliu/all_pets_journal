import 'weight_unit.dart';

enum PetSpecies { cat, dog, bird, aquatic, reptile, turtle, rodent, other }

extension PetSpeciesX on PetSpecies {
  String get label => switch (this) {
    PetSpecies.cat => '猫',
    PetSpecies.dog => '狗',
    PetSpecies.bird => '鸟类',
    PetSpecies.aquatic => '水族',
    PetSpecies.reptile => '爬宠',
    PetSpecies.turtle => '乌龟类',
    PetSpecies.rodent => '鼠类',
    PetSpecies.other => '其它',
  };

  String get code => name;
}

enum PetManagementUnit { individual, group, enclosure, aquarium }

extension PetManagementUnitX on PetManagementUnit {
  String get label => switch (this) {
    PetManagementUnit.individual => '个体',
    PetManagementUnit.group => '群体',
    PetManagementUnit.enclosure => '笼舍',
    PetManagementUnit.aquarium => '鱼缸',
  };
}

enum PetGender { male, female, unknown, notApplicable }

extension PetGenderX on PetGender {
  String get label => switch (this) {
    PetGender.male => '公',
    PetGender.female => '母',
    PetGender.unknown => '未知',
    PetGender.notApplicable => '不适用',
  };
}

class Pet {
  Pet({
    required this.id,
    required this.userId,
    required this.name,
    required this.species,
    required this.managementUnit,
    required String breed,
    required this.gender,
    this.arrivalDate,
    required this.currentMetric,
    required this.avatarColorValue,
    this.breedId,
    String? breedDisplayName,
    this.customBreedName,
    this.birthDate,
    this.weightValue,
    this.weightUnit,
    this.notes = '',
    this.speciesDetails = const {},
    this.legalStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
    this.operationId,
    this.avatarMediaId,
  }) : breedDisplayName = breedDisplayName ?? breed,
       createdAt = createdAt ?? DateTime.now().toLocal(),
       updatedAt = updatedAt ?? createdAt ?? DateTime.now().toLocal();

  final String id;
  final String userId;
  final String name;
  final PetSpecies species;
  final PetManagementUnit managementUnit;
  final String? breedId;
  final String? breedDisplayName;
  final String? customBreedName;
  final PetGender gender;
  final DateTime? birthDate;
  final DateTime? arrivalDate;
  final String currentMetric;
  final double? weightValue;
  final WeightUnit? weightUnit;
  final int avatarColorValue;
  final String notes;
  final Map<String, String> speciesDetails;
  final String? legalStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? operationId;
  final String? avatarMediaId;

  String get breed {
    final custom = customBreedName?.trim();
    if (custom != null && custom.isNotEmpty) {
      return custom;
    }
    final display = breedDisplayName?.trim();
    return display == null || display.isEmpty ? '未填写' : display;
  }

  Pet copyWith({
    String? id,
    String? userId,
    String? name,
    PetSpecies? species,
    PetManagementUnit? managementUnit,
    String? breed,
    String? breedId,
    String? breedDisplayName,
    String? customBreedName,
    bool clearCustomBreedName = false,
    PetGender? gender,
    DateTime? birthDate,
    bool clearBirthDate = false,
    DateTime? arrivalDate,
    bool clearArrivalDate = false,
    String? currentMetric,
    double? weightValue,
    WeightUnit? weightUnit,
    bool clearWeight = false,
    int? avatarColorValue,
    String? notes,
    Map<String, String>? speciesDetails,
    String? legalStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    String? operationId,
    String? avatarMediaId,
    bool clearAvatarMediaId = false,
  }) {
    return Pet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      species: species ?? this.species,
      managementUnit: managementUnit ?? this.managementUnit,
      breed: breed ?? this.breed,
      breedId: breedId ?? this.breedId,
      breedDisplayName:
          breedDisplayName ?? breed ?? this.breedDisplayName ?? this.breed,
      customBreedName: clearCustomBreedName
          ? null
          : customBreedName ?? this.customBreedName,
      gender: gender ?? this.gender,
      birthDate: clearBirthDate ? null : birthDate ?? this.birthDate,
      arrivalDate: clearArrivalDate ? null : arrivalDate ?? this.arrivalDate,
      currentMetric: currentMetric ?? this.currentMetric,
      weightValue: clearWeight ? null : weightValue ?? this.weightValue,
      weightUnit: clearWeight ? null : weightUnit ?? this.weightUnit,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      notes: notes ?? this.notes,
      speciesDetails: speciesDetails ?? this.speciesDetails,
      legalStatus: legalStatus ?? this.legalStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : deletedAt ?? this.deletedAt,
      operationId: operationId ?? this.operationId,
      avatarMediaId: clearAvatarMediaId
          ? null
          : avatarMediaId ?? this.avatarMediaId,
    );
  }

  String ageLabel([DateTime? reference]) {
    if (birthDate == null) {
      return managementUnit == PetManagementUnit.aquarium ? '建缸档案' : '年龄未知';
    }
    final now = reference ?? DateTime.now().toLocal();
    var years = now.year - birthDate!.year;
    var months = now.month - birthDate!.month;
    if (now.day < birthDate!.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years > 0) {
      return months > 0 ? '$years 岁 $months 个月' : '$years 岁';
    }
    return '${months.clamp(0, 11)} 个月';
  }

  String get subtitle => '${species.label} · $breed';
}
