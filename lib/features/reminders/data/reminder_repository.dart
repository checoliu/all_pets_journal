import '../../../models/pet_reminder.dart';

abstract interface class ReminderRepository {
  List<PetReminder> getAll();

  bool addIfAbsent(PetReminder reminder);

  bool upsert(PetReminder reminder);

  bool delete(String id);
}
