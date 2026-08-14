import 'dart:async';

import '../../../models/pet_record.dart';
import 'record_repository.dart';

class InMemoryRecordRepository implements RecordRepository {
  InMemoryRecordRepository([Iterable<PetRecord> seed = const []])
    : _records = {for (final record in seed) record.id: record};
  final Map<String, PetRecord> _records;
  final StreamController<List<PetRecord>> _changes =
      StreamController.broadcast();

  @override
  List<PetRecord> getAll() => List.unmodifiable(
    _records.values.where((item) => item.deletedAt == null),
  );
  @override
  PetRecord? getById(String id) =>
      _records[id]?.deletedAt == null ? _records[id] : null;
  @override
  bool addIfAbsent(PetRecord record) {
    if (_records.containsKey(record.id)) return false;
    _records[record.id] = record;
    _changes.add(getAll());
    return true;
  }
}
