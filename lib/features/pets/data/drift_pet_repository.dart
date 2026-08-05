import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/database_exceptions.dart';
import '../../../core/persistence/mappers/pet_row_mapper.dart';
import '../../../models/pet.dart';
import 'pet_repository.dart';

class DriftPetRepository implements PetRepository {
  const DriftPetRepository(this._database, this._mapper);

  final AppDatabase _database;
  final PetRowMapper _mapper;

  @override
  Stream<List<Pet>> watchAllPets() {
    final query = _database.select(_database.pets)
      ..where((table) => table.deletedAt.isNull())
      ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);
    return query.watch().map(
      (rows) => List.unmodifiable(rows.map(_mapper.fromRow)),
    );
  }

  @override
  Future<List<Pet>> getAllPets() async {
    final query = _database.select(_database.pets)
      ..where((table) => table.deletedAt.isNull())
      ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]);
    return List.unmodifiable((await query.get()).map(_mapper.fromRow));
  }

  @override
  Future<Pet?> getPetById(String id) async {
    final query = _database.select(_database.pets)
      ..where((table) => table.id.equals(id) & table.deletedAt.isNull());
    return (await query.getSingleOrNull())?.let(_mapper.fromRow);
  }

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) async {
    try {
      return await _database.transaction(() async {
        final existingByOperation = await _findByOperationId(operationId);
        if (existingByOperation != null) {
          return _mapper.fromRow(existingByOperation);
        }
        final existingById = await (_database.select(
          _database.pets,
        )..where((table) => table.id.equals(pet.id))).getSingleOrNull();
        if (existingById != null) {
          return _mapper.fromRow(existingById);
        }
        final created = pet.copyWith(
          operationId: operationId,
          updatedAt: pet.updatedAt.toLocal(),
        );
        await _database
            .into(_database.pets)
            .insert(_mapper.toCompanion(created, operationId: operationId));
        return created;
      });
    } on AppPersistenceException {
      rethrow;
    } on Object catch (error) {
      throw RepositoryWriteException(
        code: 'pet_create_failed',
        message: '宠物档案暂时无法保存',
        cause: error,
      );
    }
  }

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) async {
    try {
      final current = await (_database.select(
        _database.pets,
      )..where((table) => table.id.equals(pet.id))).getSingleOrNull();
      if (current == null || current.deletedAt != null) {
        throw const RepositoryWriteException(
          code: 'pet_not_found',
          message: '未找到需要更新的宠物档案',
        );
      }
      if (current.operationId == operationId) {
        return _mapper.fromRow(current);
      }
      final updated = pet.copyWith(
        operationId: operationId,
        updatedAt: pet.updatedAt.toLocal(),
      );
      await (_database.update(_database.pets)
            ..where((table) => table.id.equals(pet.id)))
          .write(_mapper.toCompanion(updated, operationId: operationId));
      return updated;
    } on AppPersistenceException {
      rethrow;
    } on Object catch (error) {
      throw RepositoryWriteException(
        code: 'pet_update_failed',
        message: '宠物档案暂时无法更新',
        cause: error,
      );
    }
  }

  @override
  Future<void> deletePet({
    required String operationId,
    required String id,
  }) async {
    try {
      final row = await (_database.select(
        _database.pets,
      )..where((table) => table.id.equals(id))).getSingleOrNull();
      if (row == null ||
          row.deletedAt != null ||
          row.operationId == operationId) {
        return;
      }
      await (_database.update(
        _database.pets,
      )..where((table) => table.id.equals(id))).write(
        PetsCompanion(
          deletedAt: Value(DateTime.now().toUtc()),
          updatedAt: Value(DateTime.now().toUtc()),
          operationId: Value(operationId),
        ),
      );
    } on Object catch (error) {
      throw RepositoryWriteException(
        code: 'pet_delete_failed',
        message: '宠物档案暂时无法删除',
        cause: error,
      );
    }
  }

  @override
  Future<int> countPets() async {
    final countExpression = _database.pets.id.count();
    final query = _database.selectOnly(_database.pets)
      ..addColumns([countExpression])
      ..where(_database.pets.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(countExpression) ?? 0;
  }

  Future<PetRow?> _findByOperationId(String operationId) {
    final query = _database.select(_database.pets)
      ..where((table) => table.operationId.equals(operationId));
    return query.getSingleOrNull();
  }
}

extension _NullableLet<T> on T? {
  R? let<R>(R Function(T value) transform) {
    final value = this;
    return value == null ? null : transform(value);
  }
}
