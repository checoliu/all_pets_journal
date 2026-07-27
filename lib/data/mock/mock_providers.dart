import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/guide.dart';
import '../../models/care_completion.dart';
import '../../models/care_task.dart';
import '../../models/pet.dart';
import '../../models/pet_record.dart';
import '../../models/pet_reminder.dart';
import '../../features/care/providers/care_providers.dart';
import '../../features/pets/data/in_memory_pet_repository.dart';
import '../../features/pets/data/pet_repository.dart';
import '../../features/records/providers/record_providers.dart';
import '../../features/reminders/providers/reminder_providers.dart';
import 'mock_data.dart';

final petEditClockProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime.now().toLocal();
});

final petRepositoryProvider = Provider<PetRepository>((ref) {
  return InMemoryPetRepository(mockPets);
});

class PetListNotifier extends Notifier<List<Pet>> {
  late PetRepository _repository;

  @override
  List<Pet> build() {
    _repository = ref.watch(petRepositoryProvider);
    return _snapshot();
  }

  bool update({required String operationId, required Pet pet}) {
    final updated = _repository.update(operationId: operationId, pet: pet);
    if (updated) {
      state = _snapshot();
      if (ref.read(currentPetIdProvider) == pet.id) {
        ref.read(currentPetProvider.notifier).replace(pet);
      }
    }
    return updated;
  }

  Pet? add({
    required String operationId,
    required Pet pet,
    required bool setAsCurrent,
  }) {
    final created = _repository.add(operationId: operationId, pet: pet);
    if (created == null) {
      return null;
    }
    state = _snapshot();
    if (setAsCurrent) {
      ref.read(currentPetIdProvider.notifier).select(created.id);
    }
    return created;
  }

  List<Pet> _snapshot() => List.unmodifiable(_repository.getAll());
}

final petsProvider = NotifierProvider<PetListNotifier, List<Pet>>(
  PetListNotifier.new,
);

class CurrentPetIdNotifier extends Notifier<String> {
  @override
  String build() => ref.read(petsProvider).first.id;

  void select(String petId) {
    if (ref.read(petsProvider).any((pet) => pet.id == petId)) {
      state = petId;
      ref.read(currentPetProvider.notifier).select(petId);
    }
  }
}

final currentPetIdProvider = NotifierProvider<CurrentPetIdNotifier, String>(
  CurrentPetIdNotifier.new,
);

class CurrentPetNotifier extends Notifier<Pet> {
  @override
  Pet build() {
    final pets = ref.read(petsProvider);
    final currentId = ref.read(currentPetIdProvider);
    return pets.firstWhere(
      (pet) => pet.id == currentId,
      orElse: () => pets.first,
    );
  }

  void select(String petId) {
    final pets = ref.read(petsProvider);
    state = pets.firstWhere((pet) => pet.id == petId, orElse: () => state);
  }

  void replace(Pet pet) {
    if (state.id == pet.id) {
      state = pet;
    }
  }
}

final currentPetProvider = NotifierProvider<CurrentPetNotifier, Pet>(
  CurrentPetNotifier.new,
);

final currentPetRecordsProvider = Provider<List<PetRecord>>((ref) {
  final petId = ref.watch(currentPetIdProvider);
  final generatedRecords = ref.watch(
    careLoopProvider.select((state) => state.generatedRecords),
  );
  final localRecords = ref.watch(recordListProvider);
  final records = [
    ...mockRecords,
    ...generatedRecords,
    ...localRecords,
  ].where((record) => record.petId == petId).toList();
  records.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  return records;
});

final todayCareTasksProvider = Provider<List<CareTask>>((ref) {
  final state = ref.watch(careLoopProvider);
  final scope = ref.watch(careTaskScopeProvider);
  final currentPetId = ref.watch(currentPetIdProvider);
  final now = ref.watch(careClockProvider)();
  final tasks = state.tasks.where((task) {
    final belongsToScope =
        scope == CareTaskScope.allPets || task.petId == currentPetId;
    final belongsToToday =
        _sameDay(task.scheduledAt, now) ||
        (task.resolvedAt != null && _sameDay(task.resolvedAt!, now)) ||
        task.status == CareTaskStatus.overdue;
    return belongsToScope && belongsToToday;
  }).toList();
  tasks.sort((a, b) {
    final rankComparison = _careTaskRank(
      a,
      now,
    ).compareTo(_careTaskRank(b, now));
    return rankComparison != 0
        ? rankComparison
        : a.scheduledAt.compareTo(b.scheduledAt);
  });
  return List.unmodifiable(tasks);
});

final careHistoryTasksProvider = Provider<List<CareTask>>((ref) {
  final tasks = ref
      .watch(careLoopProvider)
      .tasks
      .where(
        (task) =>
            task.status == CareTaskStatus.completed ||
            task.status == CareTaskStatus.skipped ||
            task.status == CareTaskStatus.overdue,
      )
      .toList();
  tasks.sort((a, b) {
    final aTime = a.resolvedAt ?? a.dueAt ?? a.scheduledAt;
    final bTime = b.resolvedAt ?? b.dueAt ?? b.scheduledAt;
    return bTime.compareTo(aTime);
  });
  return List.unmodifiable(tasks);
});

final latestCareCompletionProvider = Provider.family<CareCompletion?, String>((
  ref,
  taskId,
) {
  final completions =
      ref
          .watch(careLoopProvider)
          .completions
          .where((completion) => completion.taskId == taskId)
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  return completions.isEmpty ? null : completions.first;
});

final currentPetRemindersProvider = Provider<List<PetReminder>>((ref) {
  final petId = ref.watch(currentPetIdProvider);
  final reminders = ref
      .watch(reminderListProvider)
      .where((reminder) => reminder.petId == petId)
      .toList();
  reminders.sort((a, b) {
    final pin = (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0);
    if (pin != 0) {
      return pin;
    }
    final important = (b.isImportant ? 1 : 0).compareTo(a.isImportant ? 1 : 0);
    return important != 0 ? important : a.dueAt.compareTo(b.dueAt);
  });
  return reminders;
});

final currentQuickActionsProvider = Provider<List<String>>((ref) {
  final species = ref.watch(currentPetProvider).species;
  return quickActionsBySpecies[species] ??
      quickActionsBySpecies[PetSpecies.other]!;
});

final filteredGuidesProvider = Provider<List<GuideArticle>>((ref) {
  final species = ref.watch(currentPetProvider).species;
  return mockGuides.where((guide) => guide.species == species).toList();
});

final filteredGuideCategoriesProvider = Provider<List<GuideCategory>>((ref) {
  final species = ref.watch(currentPetProvider).species;
  return mockGuideCategories
      .where((category) => category.species == species)
      .toList();
});

final guideByIdProvider = Provider.family<GuideArticle?, String>((
  ref,
  guideId,
) {
  for (final guide in mockGuides) {
    if (guide.id == guideId) {
      return guide;
    }
  }
  return null;
});

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int _careTaskRank(CareTask task, DateTime now) {
  if (task.status == CareTaskStatus.overdue) {
    return 0;
  }
  if (task.status == CareTaskStatus.pending &&
      task.dueAt != null &&
      task.dueAt!.isAfter(now) &&
      task.dueAt!.difference(now) <= const Duration(hours: 1)) {
    return 1;
  }
  return switch (task.status) {
    CareTaskStatus.pending => 2,
    CareTaskStatus.completed => 3,
    CareTaskStatus.skipped => 4,
    CareTaskStatus.cancelled => 5,
    CareTaskStatus.overdue => 0,
  };
}
