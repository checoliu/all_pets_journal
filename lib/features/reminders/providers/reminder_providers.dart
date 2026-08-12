import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/mock/mock_data.dart';
import '../../../models/pet_reminder.dart';
import '../data/in_memory_reminder_repository.dart';
import '../data/reminder_repository.dart';

final reminderClockProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime.now().toLocal();
});

typedef ReminderDatePicker =
    Future<DateTime?> Function(BuildContext context, DateTime initialDate);

typedef ReminderTimePicker =
    Future<TimeOfDay?> Function(BuildContext context, TimeOfDay initialTime);

final reminderDatePickerProvider = Provider<ReminderDatePicker>((ref) {
  return (context, initialDate) => showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    helpText: '选择提醒日期',
    cancelText: '取消',
    confirmText: '下一步',
  );
});

final reminderTimePickerProvider = Provider<ReminderTimePicker>((ref) {
  return (context, initialTime) => showTimePicker(
    context: context,
    initialTime: initialTime,
    helpText: '选择提醒时间',
    cancelText: '取消',
    confirmText: '确定',
  );
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return InMemoryReminderRepository(mockReminders);
});

class ReminderListNotifier extends Notifier<List<PetReminder>> {
  late ReminderRepository _repository;
  late DateTime Function() _clock;

  @override
  List<PetReminder> build() {
    _repository = ref.watch(reminderRepositoryProvider);
    _clock = ref.watch(reminderClockProvider);
    return _snapshot();
  }

  bool create({required String petId, required String title, DateTime? dueAt}) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 60) {
      return false;
    }
    final now = _clock();
    final reminder = PetReminder(
      id:
          'reminder-local-${now.microsecondsSinceEpoch}-'
          '${_repository.getAll().length}',
      petId: petId,
      type: 'custom',
      title: cleanTitle,
      dueAt: (dueAt ?? now.add(const Duration(hours: 1))).toLocal(),
      scheduleLabel: '单次',
    );
    final created = _repository.addIfAbsent(reminder);
    if (created) {
      state = _snapshot();
    }
    return created;
  }

  bool updateTitle({required String id, required String title}) {
    return update(id: id, title: title);
  }

  bool update({required String id, required String title, DateTime? dueAt}) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 60) {
      return false;
    }
    final reminder = _find(id);
    if (reminder == null) {
      return false;
    }
    return _update(
      reminder.copyWith(
        title: cleanTitle,
        dueAt: dueAt?.toLocal() ?? reminder.dueAt,
      ),
    );
  }

  bool togglePinned(String id) {
    final reminder = _find(id);
    return reminder != null &&
        _update(reminder.copyWith(isPinned: !reminder.isPinned));
  }

  bool toggleImportant(String id) {
    final reminder = _find(id);
    return reminder != null &&
        _update(reminder.copyWith(isImportant: !reminder.isImportant));
  }

  bool setCompleted({required String id, required bool completed}) {
    final reminder = _find(id);
    if (reminder == null || reminder.isCompleted == completed) {
      return reminder != null;
    }
    return _update(
      reminder.copyWith(
        isCompleted: completed,
        completedAt: completed ? _clock() : null,
        clearCompletedAt: !completed,
      ),
    );
  }

  bool delete(String id) {
    final deleted = _repository.delete(id);
    if (deleted) {
      state = _snapshot();
    }
    return deleted;
  }

  PetReminder? _find(String id) {
    for (final reminder in _repository.getAll()) {
      if (reminder.id == id) {
        return reminder;
      }
    }
    return null;
  }

  bool _update(PetReminder reminder) {
    final updated = _repository.upsert(reminder);
    if (updated) {
      state = _snapshot();
    }
    return updated;
  }

  List<PetReminder> _snapshot() => List.unmodifiable(_repository.getAll());
}

final reminderListProvider =
    NotifierProvider<ReminderListNotifier, List<PetReminder>>(
      ReminderListNotifier.new,
    );
