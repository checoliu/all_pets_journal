import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/mappers/d2_time.dart';
import '../../../core/persistence/mappers/pet_record_row_mapper.dart';
import '../../../core/persistence/tables/pet_records_table.dart';
import '../../../models/pet_record.dart';
import 'record_repository.dart';

class DriftRecordRepository implements PersistedRecordRepository {
  DriftRecordRepository(this._database, this._mapper);

  final AppDatabase _database;
  final PetRecordRowMapper _mapper;
  final List<PetRecord> _cache = [];

  @override
  List<PetRecord> getAll() => List.unmodifiable(_cache);
  @override
  PetRecord? getById(String id) {
    for (final item in _cache) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  bool addIfAbsent(PetRecord record) => throw UnsupportedError('请使用异步 create');

  @override
  Stream<List<PetRecord>> watchAll() {
    final query = _activeQuery()
      ..orderBy([
        (table) => OrderingTerm.desc(table.occurredAt),
        (table) => OrderingTerm.desc(table.id),
      ]);
    return query.watch().map((rows) {
      final records = List<PetRecord>.unmodifiable(rows.map(_mapper.fromRow));
      _cache
        ..clear()
        ..addAll(records);
      return records;
    });
  }

  @override
  Future<PetRecord?> fetchById(String id) async {
    final query = _activeQuery()..where((table) => table.id.equals(id));
    return (await query.getSingleOrNull())?.let(_mapper.fromRow);
  }

  @override
  Future<PetRecord> create(PetRecord record) async {
    _validate(record, creating: true);
    await _database
        .into(_database.petRecords)
        .insert(_mapper.toCompanion(record));
    return (await fetchById(record.id))!;
  }

  @override
  Future<PetRecord> update(PetRecord record) async {
    _validate(record, creating: false);
    final changed =
        await (_database.update(_database.petRecords)..where(
              (table) => table.id.equals(record.id) & table.deletedAt.isNull(),
            ))
            .write(_mapper.toCompanion(record));
    if (changed != 1) throw StateError('记录不存在或已删除');
    return (await fetchById(record.id))!;
  }

  @override
  Future<bool> softDelete(String id, {required DateTime at}) async {
    final changed =
        await (_database.update(
              _database.petRecords,
            )..where((table) => table.id.equals(id) & table.deletedAt.isNull()))
            .write(
              PetRecordsCompanion(
                deletedAt: Value(normalizeToSecond(at)),
                updatedAt: Value(normalizeToSecond(at)),
              ),
            );
    return changed == 1;
  }

  @override
  Future<List<PetRecord>> byPet(String petId) async {
    final query = _activeQuery()
      ..where((table) => table.petId.equals(petId))
      ..orderBy([(table) => OrderingTerm.desc(table.occurredAt)]);
    return List.unmodifiable((await query.get()).map(_mapper.fromRow));
  }

  @override
  Future<List<PetRecord>> byPetAndRange(
    String petId,
    DateTime startInclusive,
    DateTime endExclusive,
  ) async {
    final query = _activeQuery()
      ..where(
        (table) =>
            table.petId.equals(petId) &
            table.occurredAt.isBiggerOrEqualValue(
              normalizeToSecond(startInclusive),
            ) &
            table.occurredAt.isSmallerThanValue(
              normalizeToSecond(endExclusive),
            ),
      )
      ..orderBy([(table) => OrderingTerm.desc(table.occurredAt)]);
    return List.unmodifiable((await query.get()).map(_mapper.fromRow));
  }

  @override
  Future<PetRecord?> latestByType(String petId, PetRecordType type) async {
    final query = _activeQuery()
      ..where(
        (table) =>
            table.petId.equals(petId) &
            table.recordType.equals(type.persistenceCode),
      )
      ..orderBy([(table) => OrderingTerm.desc(table.occurredAt)])
      ..limit(1);
    return (await query.getSingleOrNull())?.let(_mapper.fromRow);
  }

  SimpleSelectStatement<PetRecords, PetRecordRow> _activeQuery() =>
      _database.select(_database.petRecords)..where(
        (table) =>
            table.deletedAt.isNull() &
            table.petId.isInQuery(
              _database.selectOnly(_database.pets)
                ..addColumns([_database.pets.id])
                ..where(_database.pets.deletedAt.isNull()),
            ),
      );

  void _validate(PetRecord record, {required bool creating}) {
    final now = DateTime.now().toLocal();
    if (record.title.trim().isEmpty || record.title.trim().length > 100) {
      throw ArgumentError.value(record.title, 'title');
    }
    if (creating && record.occurredAt.isAfter(now)) {
      throw ArgumentError.value(record.occurredAt, 'occurredAt', '不能晚于当前时间');
    }
  }
}

extension _NullableLet<T> on T? {
  R? let<R>(R Function(T value) transform) =>
      this == null ? null : transform(this as T);
}
