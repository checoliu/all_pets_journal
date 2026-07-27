import '../../../models/pet_record.dart';
import 'record_repository.dart';

class InMemoryRecordRepository implements RecordRepository {
  InMemoryRecordRepository([Iterable<PetRecord> seed = const []])
    : _records = {for (final record in seed) record.id: record};

  final Map<String, PetRecord> _records;

  @override
  List<PetRecord> getAll() => List.unmodifiable(_records.values);

  @override
  PetRecord? getById(String id) => _records[id];

  @override
  bool addIfAbsent(PetRecord record) {
    if (_records.containsKey(record.id)) {
      return false;
    }
    _records[record.id] = record;
    return true;
  }
}
