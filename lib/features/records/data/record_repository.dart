import '../../../models/pet_record.dart';

abstract interface class RecordRepository {
  List<PetRecord> getAll();

  PetRecord? getById(String id);

  bool addIfAbsent(PetRecord record);
}
