enum PetSpecies { cat, dog, bird, aquatic, reptile, smallPet, other }

extension PetSpeciesX on PetSpecies {
  String get label => switch (this) {
    PetSpecies.cat => '猫',
    PetSpecies.dog => '狗',
    PetSpecies.bird => '鸟类',
    PetSpecies.aquatic => '水族',
    PetSpecies.reptile => '爬宠',
    PetSpecies.smallPet => '小型宠物',
    PetSpecies.other => '其他',
  };

  String get code => switch (this) {
    PetSpecies.smallPet => 'small_pet',
    _ => name,
  };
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
  const Pet({
    required this.id,
    required this.userId,
    required this.name,
    required this.species,
    required this.managementUnit,
    required this.breed,
    required this.gender,
    required this.arrivalDate,
    required this.currentMetric,
    required this.avatarColorValue,
    this.birthDate,
    this.notes = '',
    this.speciesDetails = const {},
  });

  final String id;
  final String userId;
  final String name;
  final PetSpecies species;
  final PetManagementUnit managementUnit;
  final String breed;
  final PetGender gender;
  final DateTime? birthDate;
  final DateTime arrivalDate;
  final String currentMetric;
  final int avatarColorValue;
  final String notes;
  final Map<String, String> speciesDetails;

  Pet copyWith({
    String? id,
    String? userId,
    String? name,
    PetSpecies? species,
    PetManagementUnit? managementUnit,
    String? breed,
    PetGender? gender,
    DateTime? birthDate,
    bool clearBirthDate = false,
    DateTime? arrivalDate,
    String? currentMetric,
    int? avatarColorValue,
    String? notes,
    Map<String, String>? speciesDetails,
  }) {
    return Pet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      species: species ?? this.species,
      managementUnit: managementUnit ?? this.managementUnit,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      birthDate: clearBirthDate ? null : birthDate ?? this.birthDate,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      currentMetric: currentMetric ?? this.currentMetric,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      notes: notes ?? this.notes,
      speciesDetails: speciesDetails ?? this.speciesDetails,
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
