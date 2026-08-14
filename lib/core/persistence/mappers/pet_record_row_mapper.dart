import 'package:drift/drift.dart';

import '../../../models/pet_record.dart';
import '../../../models/weight_unit.dart';
import '../app_database.dart';
import 'd2_time.dart';

class PetRecordRowMapper {
  const PetRecordRowMapper();

  PetRecord fromRow(PetRecordRow row) => PetRecord(
    id: row.id,
    petId: row.petId,
    type: PetRecordTypeX.fromPersistenceCode(row.recordType),
    title: row.title,
    content: row.content ?? '',
    customTypeName: row.customTypeName,
    valueLabel: row.valueLabel,
    weightValue: row.weightValue,
    weightUnit: row.weightUnit == null
        ? null
        : WeightUnitX.fromCode(row.weightUnit!),
    occurredAt: readLocal(row.occurredAt),
    createdAt: readLocal(row.createdAt),
    updatedAt: readLocal(row.updatedAt),
    deletedAt: row.deletedAt?.toLocal(),
  );

  PetRecordsCompanion toCompanion(PetRecord record) =>
      PetRecordsCompanion.insert(
        id: record.id,
        petId: record.petId,
        recordType: record.type.persistenceCode,
        title: record.title.trim(),
        content: Value(_clean(record.content)),
        customTypeName: Value(_clean(record.customTypeName)),
        valueLabel: Value(_clean(record.valueLabel)),
        weightValue: Value(record.weightValue),
        weightUnit: Value(record.weightUnit?.code),
        occurredAt: normalizeToSecond(record.occurredAt),
        createdAt: normalizeToSecond(record.createdAt),
        updatedAt: normalizeToSecond(record.updatedAt),
        deletedAt: Value(
          record.deletedAt == null
              ? null
              : normalizeToSecond(record.deletedAt!),
        ),
      );

  static String? _clean(String? value) {
    final clean = value?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}
