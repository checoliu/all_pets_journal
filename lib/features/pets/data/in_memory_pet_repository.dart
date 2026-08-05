import 'dart:async';

import '../../../core/persistence/database_exceptions.dart';
import '../../../models/pet.dart';
import 'pet_repository.dart';

class InMemoryPetRepository implements PetRepository {
  InMemoryPetRepository([Iterable<Pet> seed = const []])
    : _pets = {for (final pet in seed) pet.id: pet};

  final Map<String, Pet> _pets;
  final Map<String, String> _createdOperationIds = {};
  final Set<String> _processedOperationIds = {};
  final StreamController<List<Pet>> _changes =
      StreamController<List<Pet>>.broadcast();

  @override
  Stream<List<Pet>> watchAllPets() async* {
    yield _snapshot();
    yield* _changes.stream;
  }

  @override
  Future<List<Pet>> getAllPets() async => _snapshot();

  @override
  Future<Pet?> getPetById(String id) async {
    final pet = _pets[id];
    return pet?.deletedAt == null ? pet : null;
  }

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) async {
    final existingId = _createdOperationIds[operationId];
    if (existingId != null) {
      final existing = _pets[existingId];
      if (existing != null) {
        return existing;
      }
    }
    if (_pets.containsKey(pet.id)) {
      return _pets[pet.id]!;
    }
    final created = pet.copyWith(operationId: operationId);
    _pets[created.id] = created;
    _createdOperationIds[operationId] = created.id;
    _processedOperationIds.add(operationId);
    _emit();
    return created;
  }

  @override
  Future<Pet> updatePet({required String operationId, required Pet pet}) async {
    if (_processedOperationIds.contains(operationId)) {
      return _pets[pet.id] ?? pet;
    }
    if (!_pets.containsKey(pet.id)) {
      throw const RepositoryWriteException(
        code: 'pet_not_found',
        message: '未找到需要更新的宠物档案',
      );
    }
    final updated = pet.copyWith(operationId: operationId);
    _pets[updated.id] = updated;
    _processedOperationIds.add(operationId);
    _emit();
    return updated;
  }

  @override
  Future<void> deletePet({
    required String operationId,
    required String id,
  }) async {
    if (_processedOperationIds.contains(operationId)) {
      return;
    }
    final pet = _pets[id];
    if (pet == null) {
      return;
    }
    _pets[id] = pet.copyWith(
      deletedAt: DateTime.now().toLocal(),
      operationId: operationId,
    );
    _processedOperationIds.add(operationId);
    _emit();
  }

  @override
  Future<int> countPets() async => _snapshot().length;

  Future<void> close() => _changes.close();

  List<Pet> _snapshot() {
    final pets = _pets.values.where((pet) => pet.deletedAt == null).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return List.unmodifiable(pets);
  }

  void _emit() => _changes.add(_snapshot());
}
