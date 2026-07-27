enum WeightUnit { kg, g }

extension WeightUnitX on WeightUnit {
  String get label => name;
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
