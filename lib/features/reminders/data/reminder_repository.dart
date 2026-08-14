import '../../../models/pet_reminder.dart';

abstract interface class ReminderRepository {
  List<PetReminder> getAll();
  bool addIfAbsent(PetReminder reminder);
  bool upsert(PetReminder reminder);
  bool delete(String id);
}

abstract interface class PersistedReminderRepository
    implements ReminderRepository {
  Stream<List<PetReminder>> watchAll();
  Future<PetReminder?> getById(String id);
  Future<PetReminder> create(PetReminder reminder);
  Future<PetReminder> update(PetReminder reminder);
  Future<bool> softDelete(String id, {required DateTime at});
  Future<List<PetReminder>> activeByPet(String petId);
  Future<List<PetReminder>> upcomingByPet(String petId, DateTime until);
}
