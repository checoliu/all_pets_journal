import '../../../models/pet.dart';

abstract interface class PetRepository {
  List<Pet> getAll();

  Pet? getById(String id);

  Pet? add({required String operationId, required Pet pet});

  bool update({required String operationId, required Pet pet});
}
