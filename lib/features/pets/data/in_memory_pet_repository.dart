import '../../../models/pet.dart';
import 'pet_repository.dart';

class InMemoryPetRepository implements PetRepository {
  InMemoryPetRepository(Iterable<Pet> seed)
    : _pets = {for (final pet in seed) pet.id: pet};

  final Map<String, Pet> _pets;
  final Set<String> _processedOperationIds = {};

  @override
  List<Pet> getAll() => List.unmodifiable(_pets.values);

  @override
  Pet? getById(String id) => _pets[id];

  @override
  Pet? add({required String operationId, required Pet pet}) {
    if (_processedOperationIds.contains(operationId)) {
      return _pets[pet.id];
    }
    if (_pets.containsKey(pet.id)) {
      return _pets[pet.id];
    }
    _pets[pet.id] = pet;
    _processedOperationIds.add(operationId);
    return pet;
  }

  @override
  bool update({required String operationId, required Pet pet}) {
    if (_processedOperationIds.contains(operationId)) {
      return true;
    }
    if (!_pets.containsKey(pet.id)) {
      return false;
    }
    _pets[pet.id] = pet;
    _processedOperationIds.add(operationId);
    return true;
  }
}
