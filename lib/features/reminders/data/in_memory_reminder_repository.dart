import '../../../models/pet_reminder.dart';
import 'reminder_repository.dart';

class InMemoryReminderRepository implements ReminderRepository {
  InMemoryReminderRepository([Iterable<PetReminder> seed = const []])
    : _reminders = {for (final reminder in seed) reminder.id: reminder};

  final Map<String, PetReminder> _reminders;

  @override
  List<PetReminder> getAll() => List.unmodifiable(_reminders.values);

  @override
  bool addIfAbsent(PetReminder reminder) {
    if (_reminders.containsKey(reminder.id)) {
      return false;
    }
    _reminders[reminder.id] = reminder;
    return true;
  }

  @override
  bool upsert(PetReminder reminder) {
    if (!_reminders.containsKey(reminder.id)) {
      return false;
    }
    _reminders[reminder.id] = reminder;
    return true;
  }

  @override
  bool delete(String id) => _reminders.remove(id) != null;
}
