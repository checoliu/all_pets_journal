import 'dart:async';

import '../../../models/pet_reminder.dart';
import 'reminder_repository.dart';

class InMemoryReminderRepository implements ReminderRepository {
  InMemoryReminderRepository([Iterable<PetReminder> seed = const []])
    : _items = {for (final item in seed) item.id: item};
  final Map<String, PetReminder> _items;
  final StreamController<List<PetReminder>> _changes =
      StreamController.broadcast();

  @override
  List<PetReminder> getAll() =>
      List.unmodifiable(_items.values.where((item) => item.deletedAt == null));
  @override
  bool addIfAbsent(PetReminder reminder) {
    if (_items.containsKey(reminder.id)) return false;
    _items[reminder.id] = reminder;
    _changes.add(getAll());
    return true;
  }

  @override
  bool upsert(PetReminder reminder) {
    if (!_items.containsKey(reminder.id)) return false;
    _items[reminder.id] = reminder;
    _changes.add(getAll());
    return true;
  }

  @override
  bool delete(String id) {
    final removed = _items.remove(id) != null;
    if (removed) _changes.add(getAll());
    return removed;
  }
}
