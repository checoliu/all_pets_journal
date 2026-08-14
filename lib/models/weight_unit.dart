enum WeightUnit { kg, g }

extension WeightUnitX on WeightUnit {
  String get label => name;

  String get code => name;

  static WeightUnit fromCode(String code) => switch (code) {
    'kg' => WeightUnit.kg,
    'g' => WeightUnit.g,
    _ => throw FormatException('未知的重量单位代码：$code'),
  };
}

enum WeightUnitPreference { byPet, kg, g }

extension WeightUnitPreferenceX on WeightUnitPreference {
  String get label => switch (this) {
    WeightUnitPreference.byPet => '按宠物自动',
    WeightUnitPreference.kg => 'kg',
    WeightUnitPreference.g => 'g',
  };

  WeightUnit? get fixedUnit => switch (this) {
    WeightUnitPreference.byPet => null,
    WeightUnitPreference.kg => WeightUnit.kg,
    WeightUnitPreference.g => WeightUnit.g,
  };
}
