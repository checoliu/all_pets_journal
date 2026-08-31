import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/persistence/persistence_providers.dart';
import '../../models/guide.dart';
import '../../models/care_completion.dart';
import '../../models/care_task.dart';
import '../../models/pet.dart';
import '../../models/pet_record.dart';
import '../../models/pet_reminder.dart';
import '../../features/care/providers/care_providers.dart';
import '../../features/records/providers/record_providers.dart';
import '../../features/reminders/providers/reminder_providers.dart';
import 'mock_data.dart';

export '../../core/persistence/persistence_providers.dart'
    show
        currentPetIdProvider,
        currentPetProvider,
        gentleMotionEnabledProvider,
        idGeneratorProvider,
        inAppRemindersEnabledProvider,
        petByIdProvider,
        petMutationProvider,
        petPhotoActionServiceProvider,
        petRepositoryProvider,
        petsProvider,
        userPreferenceControllerProvider,
        userPreferenceRepositoryProvider,
        userPreferencesProvider,
        weightUnitPreferenceProvider;

final petEditClockProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime.now().toLocal();
});

/// 仅由测试或显式示例投影覆盖；生产运行时为空。
final demoRecordProjectionProvider = Provider<List<PetRecord>>(
  (ref) => const [],
);

final currentPetRecordsProvider = Provider<List<PetRecord>>((ref) {
  final petId = ref.watch(currentPetIdProvider);
  if (petId == null) {
    return const <PetRecord>[];
  }
  final localRecords = ref.watch(recordListProvider);
  final demoRecords = ref.watch(demoRecordProjectionProvider);
  final records = [
    ...demoRecords,
    ...localRecords,
  ].where((record) => record.petId == petId).toList();
  records.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  return records;
});

final todayCareTasksProvider = Provider<List<CareTask>>((ref) {
  final state = ref.watch(careLoopProvider);
  final activePetIds = {
    for (final pet in ref.watch(petsProvider).value ?? const <Pet>[]) pet.id,
  };
  final scope = ref.watch(careTaskScopeProvider);
  final currentPetId = ref.watch(currentPetIdProvider);
  final now = ref.watch(careClockProvider)();
  final tasks = state.tasks.where((task) {
    if (!activePetIds.contains(task.petId)) {
      return false;
    }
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
  final activePetIds = {
    for (final pet in ref.watch(petsProvider).value ?? const <Pet>[]) pet.id,
  };
  final tasks = ref
      .watch(careLoopProvider)
      .tasks
      .where(
        (task) =>
            activePetIds.contains(task.petId) &&
                task.status == CareTaskStatus.completed ||
            activePetIds.contains(task.petId) &&
                task.status == CareTaskStatus.skipped ||
            activePetIds.contains(task.petId) &&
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
  if (petId == null) {
    return const <PetReminder>[];
  }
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
  final species = ref.watch(currentPetProvider)?.species ?? PetSpecies.other;
  return quickActionsBySpecies[species] ??
      quickActionsBySpecies[PetSpecies.other]!;
});

// Guide 已从主产品表面移除；以下 Provider 暂供遗留静态内容代码与测试使用。
final filteredGuidesProvider = Provider<List<GuideArticle>>((ref) {
  final species = ref.watch(currentPetProvider)?.species;
  if (species == null) {
    return const <GuideArticle>[];
  }
  return mockGuides.where((guide) => guide.species == species).toList();
});

final filteredGuideCategoriesProvider = Provider<List<GuideCategory>>((ref) {
  final species = ref.watch(currentPetProvider)?.species;
  if (species == null) {
    return const <GuideCategory>[];
  }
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
