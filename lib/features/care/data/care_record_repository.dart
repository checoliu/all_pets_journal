import '../../../models/pet_record.dart';

abstract interface class CareRecordRepository {
  List<PetRecord> getAll();

  bool addIfAbsent(PetRecord record);
}
