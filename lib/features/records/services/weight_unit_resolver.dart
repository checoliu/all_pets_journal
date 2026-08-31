import '../../../models/pet.dart';
import '../../../models/pet_record.dart';
import '../../../models/weight_unit.dart';

WeightUnit? resolveDefaultWeightUnit({
  required WeightUnitPreference preference,
  required Pet pet,
  required Iterable<PetRecord> records,
}) {
  final fixedUnit = preference.fixedUnit;
  if (fixedUnit != null) {
    return fixedUnit;
  }
  return switch (pet.species) {
    PetSpecies.cat || PetSpecies.dog => WeightUnit.kg,
    PetSpecies.bird || PetSpecies.rodent => WeightUnit.g,
    PetSpecies.aquatic ||
    PetSpecies.reptile ||
    PetSpecies.turtle ||
    PetSpecies.other => _latestWeightUnit(pet.id, records),
  };
}

WeightUnit? _latestWeightUnit(String petId, Iterable<PetRecord> records) {
  final weightRecords =
      records
          .where(
            (record) =>
                record.petId == petId && record.type == PetRecordType.weight,
          )
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  for (final record in weightRecords) {
    if (record.weightUnit != null) {
      return record.weightUnit;
    }
    final parsed = _parseLegacyValueLabel(record.valueLabel);
    if (parsed != null) {
      return parsed;
    }
  }
  return null;
}

WeightUnit? _parseLegacyValueLabel(String? valueLabel) {
  final normalized = valueLabel?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  if (RegExp(r'(^|\s)kg$').hasMatch(normalized)) {
    return WeightUnit.kg;
  }
  if (RegExp(r'(^|\s)g$').hasMatch(normalized)) {
    return WeightUnit.g;
  }
  return null;
}
