import 'dart:async';

import 'package:all_pets_journal/core/persistence/bootstrap/app_bootstrap_controller.dart';
import 'package:all_pets_journal/core/persistence/bootstrap/app_bootstrap_state.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/settings/data/in_memory_user_preference_repository.dart';
import 'package:all_pets_journal/features/settings/data/user_preference_repository.dart';
import 'package:all_pets_journal/models/user_preferences.dart';
import 'package:all_pets_journal/models/care_task.dart';
import 'package:all_pets_journal/features/records/data/in_memory_record_repository.dart';
import 'package:all_pets_journal/features/records/data/record_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_task_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_completion_repository.dart';
import 'package:all_pets_journal/features/care/data/in_memory_care_record_repository.dart';
import 'package:all_pets_journal/features/care/data/mock_care_data.dart';
import 'package:all_pets_journal/features/care/providers/care_providers.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

class TestReadyBootstrapController extends AppBootstrapController {
  @override
  AppBootstrapState build() => const AppBootstrapState.ready();
}

List<Override> seededPersistenceOverrides({
  PetRepository? petRepository,
  UserPreferenceRepository? preferenceRepository,
  RecordRepository? recordRepository,
  ReminderRepository? reminderRepository,
  bool includeCare = true,
}) {
  return [
    appBootstrapProvider.overrideWith(TestReadyBootstrapController.new),
    firstLaunchCompletionWriterProvider.overrideWithValue(() async {}),
    petRepositoryProvider.overrideWithValue(
      petRepository ?? InMemoryPetRepository(mockPets),
    ),
    userPreferenceRepositoryProvider.overrideWithValue(
      preferenceRepository ??
          InMemoryUserPreferenceRepository(
            initial: UserPreferences.defaults().copyWith(
              currentPetId: mockPets.first.id,
            ),
          ),
    ),
    recordRepositoryProvider.overrideWithValue(
      recordRepository ?? InMemoryRecordRepository(),
    ),
    demoRecordProjectionProvider.overrideWithValue(mockRecords),
    reminderRepositoryProvider.overrideWithValue(
      reminderRepository ?? InMemoryReminderRepository(mockReminders),
    ),
    if (includeCare) ...[
      careTaskRepositoryProvider.overrideWith((ref) {
        final seed = buildCareDemoSeed(ref.watch(careClockProvider)());
        final tasks = [...seed.tasks];
        for (final entry in mockReminders.indexed) {
          final (index, reminder) = entry;
          final existingIndex = tasks.indexWhere(
            (task) =>
                task.petId == reminder.petId && task.title == reminder.title,
          );
          if (existingIndex >= 0) {
            tasks[existingIndex] = tasks[existingIndex].copyWith(
              sourceReminderId: reminder.id,
              repeatRule: reminder.repeatRule,
            );
            continue;
          }
          final scheduledAt = ref
              .watch(careClockProvider)()
              .add(Duration(hours: index + 1));
          tasks.add(
            CareTask(
              id: 'test-reminder-task-${reminder.id}',
              petId: reminder.petId,
              title: reminder.title,
              taskType: CareTaskType.custom,
              scheduledAt: scheduledAt,
              dueAt: scheduledAt.add(const Duration(hours: 1)),
              repeatRule: reminder.repeatRule,
              status: CareTaskStatus.pending,
              priority: CareTaskPriority.normal,
              sourceReminderId: reminder.id,
              createdAt: reminder.createdAt,
              updatedAt: reminder.updatedAt,
            ),
          );
        }
        return InMemoryCareTaskRepository(tasks);
      }),
      careCompletionRepositoryProvider.overrideWith((ref) {
        return InMemoryCareCompletionRepository(
          buildCareDemoSeed(ref.watch(careClockProvider)()).completions,
        );
      }),
      careRecordRepositoryProvider.overrideWith((ref) {
        return InMemoryCareRecordRepository();
      }),
    ],
  ];
}

ProviderContainer createSeededPersistenceContainer({
  List<Override> overrides = const [],
  PetRepository? petRepository,
  UserPreferenceRepository? preferenceRepository,
}) {
  return ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(
        petRepository: petRepository,
        preferenceRepository: preferenceRepository,
      ),
      ...overrides,
    ],
  );
}

Future<void> waitForSeededPersistence(ProviderContainer container) async {
  final petsCompleter = Completer<void>();
  final preferencesCompleter = Completer<void>();
  final petsSubscription = container.listen(petsProvider, (_, next) {
    if (next.hasValue && !petsCompleter.isCompleted) {
      petsCompleter.complete();
    }
  }, fireImmediately: true);
  final preferencesSubscription = container.listen(userPreferencesProvider, (
    _,
    next,
  ) {
    if (next.hasValue && !preferencesCompleter.isCompleted) {
      preferencesCompleter.complete();
    }
  }, fireImmediately: true);
  try {
    await Future.wait([petsCompleter.future, preferencesCompleter.future]);
  } finally {
    petsSubscription.close();
    preferencesSubscription.close();
  }
}
