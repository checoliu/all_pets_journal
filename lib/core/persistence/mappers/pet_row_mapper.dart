import 'dart:convert';

import '../../../models/pet.dart';
import '../../../models/weight_unit.dart';
import '../app_database.dart';
import '../database_constants.dart';
import '../persistence_diagnostics.dart';

class PetRowMapper {
  const PetRowMapper({this.onDiagnostic = ignorePersistenceDiagnostic});

  final PersistenceDiagnosticSink onDiagnostic;

  Pet fromRow(PetRow row) {
    final species = _decodeSpecies(row.species, row.id);
    final gender = _decodeGender(row.sex, row.id);
    final managementMode = _decodeManagementMode(row.managementMode, row.id);
    final weightUnit = _decodeWeightUnit(row.weightUnit, row.id);
    final speciesDetails = _decodeSpeciesDetails(
      row.speciesDetailsJson,
      row.id,
    );
    final arrivalDate = row.arrivalDate?.toLocal();
    final currentMetric =
        row.currentMetric ??
        _weightMetric(row.weightValue, weightUnit) ??
        (managementMode == PetManagementUnit.aquarium ? '待补充管理信息' : '待记录体重');

    return Pet(
      id: row.id,
      userId: row.ownerId,
      name: row.name,
      species: species,
      managementUnit: managementMode,
      breed: row.customBreedName ?? row.breedDisplayName ?? '未填写',
      breedId: row.breedId,
      breedDisplayName: row.breedDisplayName,
      customBreedName: row.customBreedName,
      gender: gender,
      birthDate: row.birthDate?.toLocal(),
      arrivalDate: arrivalDate,
      currentMetric: currentMetric,
      weightValue: row.weightValue,
      weightUnit: weightUnit,
      avatarColorValue: row.avatarColorValue,
      notes: row.notes ?? '',
      speciesDetails: speciesDetails,
      legalStatus: row.legalStatus,
      createdAt: row.createdAt.toLocal(),
      updatedAt: row.updatedAt.toLocal(),
      deletedAt: row.deletedAt?.toLocal(),
      operationId: row.operationId,
      avatarMediaId: row.avatarMediaId,
    );
  }

  PetRow toRow(Pet pet, {String? operationId}) {
    return PetRow(
      id: pet.id,
      ownerId: pet.userId,
      name: pet.name.trim(),
      species: pet.species.code,
      breedId: pet.breedId,
      breedDisplayName: pet.breedDisplayName,
      customBreedName: pet.customBreedName,
      sex: _encodeGender(pet.gender),
      birthDate: pet.birthDate?.toUtc(),
      arrivalDate: pet.arrivalDate?.toUtc(),
      weightValue: pet.weightValue,
      weightUnit: pet.weightUnit?.name,
      managementMode: pet.managementUnit.name,
      currentMetric: pet.currentMetric,
      notes: _nullIfBlank(pet.notes),
      speciesDetailsJson: encodeSpeciesDetails(pet.speciesDetails),
      legalStatus: _nullIfBlank(pet.legalStatus),
      avatarColorValue: pet.avatarColorValue,
      createdAt: pet.createdAt.toUtc(),
      updatedAt: pet.updatedAt.toUtc(),
      deletedAt: pet.deletedAt?.toUtc(),
      operationId: operationId ?? pet.operationId,
      avatarMediaId: pet.avatarMediaId,
    );
  }

  PetsCompanion toCompanion(Pet pet, {String? operationId}) {
    return toRow(pet, operationId: operationId).toCompanion(false);
  }

  String encodeSpeciesDetails(Map<String, String> values) {
    return jsonEncode({
      'schemaVersion': speciesDetailsSchemaVersion,
      'values': values,
    });
  }

  Map<String, String> _decodeSpeciesDetails(String? raw, String entityId) {
    if (raw == null || raw.trim().isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('species details root must be an object');
      }
      final version = decoded['schemaVersion'];
      if (version != speciesDetailsSchemaVersion) {
        onDiagnostic(
          PersistenceDiagnostic(
            code: PersistenceDiagnosticCode.unsupportedSpeciesDetailsVersion,
            entityType: 'pet',
            entityId: entityId,
          ),
        );
        return const {};
      }
      final values = decoded['values'];
      if (values is! Map<String, Object?>) {
        throw const FormatException('species details values must be an object');
      }
      return {
        for (final entry in values.entries)
          if (entry.value is String) entry.key: entry.value! as String,
      };
    } on FormatException {
      onDiagnostic(
        PersistenceDiagnostic(
          code: PersistenceDiagnosticCode.invalidSpeciesDetails,
          entityType: 'pet',
          entityId: entityId,
        ),
      );
      return const {};
    }
  }

  PetSpecies _decodeSpecies(String value, String entityId) {
    // 旧版“小型宠物”并非稳定分类。保留旧档案，且不做破坏性迁移。
    if (value == 'small_pet') {
      return PetSpecies.other;
    }
    for (final species in PetSpecies.values) {
      if (species.code == value) {
        return species;
      }
    }
    onDiagnostic(
      PersistenceDiagnostic(
        code: PersistenceDiagnosticCode.unknownPetSpecies,
        entityType: 'pet',
        entityId: entityId,
      ),
    );
    return PetSpecies.other;
  }

  PetGender _decodeGender(String value, String entityId) {
    final result = switch (value) {
      'male' => PetGender.male,
      'female' => PetGender.female,
      'unknown' => PetGender.unknown,
      'not_applicable' => PetGender.notApplicable,
      _ => null,
    };
    if (result != null) {
      return result;
    }
    onDiagnostic(
      PersistenceDiagnostic(
        code: PersistenceDiagnosticCode.unknownPetGender,
        entityType: 'pet',
        entityId: entityId,
      ),
    );
    return PetGender.unknown;
  }

  PetManagementUnit _decodeManagementMode(String? value, String entityId) {
    for (final mode in PetManagementUnit.values) {
      if (mode.name == value) {
        return mode;
      }
    }
    if (value != null) {
      onDiagnostic(
        PersistenceDiagnostic(
          code: PersistenceDiagnosticCode.unknownManagementMode,
          entityType: 'pet',
          entityId: entityId,
        ),
      );
    }
    return PetManagementUnit.individual;
  }

  WeightUnit? _decodeWeightUnit(String? value, String entityId) {
    if (value == null) {
      return null;
    }
    for (final unit in WeightUnit.values) {
      if (unit.name == value) {
        return unit;
      }
    }
    onDiagnostic(
      PersistenceDiagnostic(
        code: PersistenceDiagnosticCode.unknownWeightUnit,
        entityType: 'pet',
        entityId: entityId,
      ),
    );
    return null;
  }

  static String _encodeGender(PetGender gender) => switch (gender) {
    PetGender.male => 'male',
    PetGender.female => 'female',
    PetGender.unknown => 'unknown',
    PetGender.notApplicable => 'not_applicable',
  };

  static String? _weightMetric(double? value, WeightUnit? unit) {
    if (value == null || unit == null) {
      return null;
    }
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '');
    return '$formatted ${unit.label}';
  }

  static String? _nullIfBlank(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}
