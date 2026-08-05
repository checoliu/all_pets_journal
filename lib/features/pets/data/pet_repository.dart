import '../../../models/pet.dart';

abstract interface class PetRepository {
  Stream<List<Pet>> watchAllPets();

  Future<List<Pet>> getAllPets();

  Future<Pet?> getPetById(String id);

  Future<Pet> createPet({required String operationId, required Pet pet});

  Future<Pet> updatePet({required String operationId, required Pet pet});

  Future<void> deletePet({required String operationId, required String id});

  Future<int> countPets();
}
