import '../../../models/pet_record.dart';

abstract interface class RecordRepository {
  List<PetRecord> getAll();
  PetRecord? getById(String id);
  bool addIfAbsent(PetRecord record);
}

abstract interface class PersistedRecordRepository implements RecordRepository {
  Stream<List<PetRecord>> watchAll();
  Future<PetRecord?> fetchById(String id);
  Future<PetRecord> create(PetRecord record);
  Future<PetRecord> update(PetRecord record);
  Future<bool> softDelete(String id, {required DateTime at});
  Future<List<PetRecord>> byPet(String petId);
  Future<List<PetRecord>> byPetAndRange(
    String petId,
    DateTime startInclusive,
    DateTime endExclusive,
  );
  Future<PetRecord?> latestByType(String petId, PetRecordType type);
}
