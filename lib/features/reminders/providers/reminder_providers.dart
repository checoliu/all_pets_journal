import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_time_picker.dart';
import '../../../core/persistence/mappers/care_task_row_mapper.dart';
import '../../../core/persistence/mappers/reminder_row_mapper.dart';
import '../../../core/persistence/local_actor_identity_service.dart';
import '../../../core/persistence/persistence_providers.dart';
import '../../../models/pet_reminder.dart';
import '../data/drift_reminder_repository.dart';
import '../data/reminder_repository.dart';
import '../services/reminder_scheduling_service.dart';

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
  return (context, initialTime) => showAppTimePicker(
    context: context,
    initialTime: initialTime,
    title: '选择提醒时间',
  );
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return DriftReminderRepository(
    ref.watch(appDatabaseProvider),
    const ReminderRowMapper(),
  );
});

final reminderSchedulingServiceProvider = Provider<ReminderSchedulingService>((
  ref,
) {
  return ReminderSchedulingService(
    ref.watch(appDatabaseProvider),
    const ReminderRowMapper(),
    const CareTaskRowMapper(),
    ref.watch(idGeneratorProvider),
    LocalActorIdentityService(ref.watch(appMetadataRepositoryProvider)),
  );
});

class ReminderListNotifier extends Notifier<List<PetReminder>> {
  late ReminderRepository _repository;
  late DateTime Function() _clock;
  ReminderSchedulingService? _schedulingService;

  @override
  List<PetReminder> build() {
    _repository = ref.watch(reminderRepositoryProvider);
    _clock = ref.watch(reminderClockProvider);
    if (_repository case final PersistedReminderRepository persisted) {
      _schedulingService = ref.watch(reminderSchedulingServiceProvider);
      final subscription = persisted.watchAll().listen((reminders) {
        state = reminders;
      });
      ref.onDispose(subscription.cancel);
    }
    return _snapshot();
  }

  Future<bool> create({
    required String petId,
    required String title,
    DateTime? dueAt,
  }) async {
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
    try {
      if (_repository is DriftReminderRepository) {
        await _schedulingService!.create(reminder);
      } else {
        if (!_repository.addIfAbsent(reminder)) return false;
      }
      state = _snapshot();
      return true;
    } on Object {
      return false;
    }
  }

  Future<bool> updateTitle({required String id, required String title}) {
    return update(id: id, title: title);
  }

  Future<bool> update({
    required String id,
    required String title,
    DateTime? dueAt,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 60) {
      return false;
    }
    final reminder = await _find(id);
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

  Future<bool> togglePinned(String id) async {
    final reminder = await _find(id);
    return reminder != null &&
        await _update(reminder.copyWith(isPinned: !reminder.isPinned));
  }

  Future<bool> toggleImportant(String id) async {
    final reminder = await _find(id);
    return reminder != null &&
        await _update(reminder.copyWith(isImportant: !reminder.isImportant));
  }

  Future<bool> delete(String id) async {
    final now = _clock();
    final deleted = _repository is DriftReminderRepository
        ? await _schedulingService!.softDelete(id, now)
        : _repository.delete(id);
    if (deleted) {
      state = _snapshot();
    }
    return deleted;
  }

  Future<bool> _update(PetReminder reminder) async {
    try {
      if (_repository is DriftReminderRepository) {
        await _schedulingService!.update(reminder);
      } else {
        if (!_repository.upsert(reminder)) return false;
      }
      state = _snapshot();
      return true;
    } on Object {
      return false;
    }
  }

  Future<PetReminder?> _find(String id) async {
    if (_repository case final PersistedReminderRepository persisted) {
      return persisted.getById(id);
    }
    for (final item in _repository.getAll()) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<PetReminder> _snapshot() => List.unmodifiable(_repository.getAll());
}

final reminderListProvider =
    NotifierProvider<ReminderListNotifier, List<PetReminder>>(
      ReminderListNotifier.new,
    );
