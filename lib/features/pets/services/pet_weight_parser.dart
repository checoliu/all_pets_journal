import '../../../models/pet.dart';
import '../../../models/weight_unit.dart';

(double, WeightUnit)? parsePetWeightMetric(String value, PetSpecies species) {
  final normalized = value.trim().toLowerCase();
  if (normalized.isEmpty) {
    return null;
  }
  final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(normalized);
  final amount = double.tryParse(match?.group(1) ?? '');
  if (amount == null) {
    return null;
  }
  final unit = normalized.contains('kg') || normalized.contains('千克')
      ? WeightUnit.kg
      : normalized.contains('g') || normalized.contains('克')
      ? WeightUnit.g
      : switch (species) {
          PetSpecies.cat || PetSpecies.dog => WeightUnit.kg,
          PetSpecies.bird || PetSpecies.smallPet => WeightUnit.g,
          _ => null,
        };
  return unit == null ? null : (amount, unit);
}

String editablePetMetric(Pet pet) {
  if (pet.species == PetSpecies.aquatic) {
    return pet.currentMetric == '待补充管理信息' ? '' : pet.currentMetric;
  }
  final value = pet.weightValue;
  final unit = pet.weightUnit;
  if (value != null && unit != null) {
    final amount = value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toString();
    return '$amount ${unit.label}';
  }
  return parsePetWeightMetric(pet.currentMetric, pet.species) == null
      ? ''
      : pet.currentMetric;
}
