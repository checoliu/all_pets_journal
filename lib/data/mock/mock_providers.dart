import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/guide.dart';
import '../../models/pet.dart';
import '../../models/pet_record.dart';
import '../../models/pet_reminder.dart';
import 'mock_data.dart';

final petsProvider = Provider<List<Pet>>((ref) => mockPets);

class CurrentPetIdNotifier extends Notifier<String> {
  @override
  String build() => mockPets.first.id;

  void select(String petId) {
    if (mockPets.any((pet) => pet.id == petId)) {
      state = petId;
    }
  }
}

final currentPetIdProvider = NotifierProvider<CurrentPetIdNotifier, String>(
  CurrentPetIdNotifier.new,
);

final currentPetProvider = Provider<Pet>((ref) {
  final pets = ref.watch(petsProvider);
  final currentId = ref.watch(currentPetIdProvider);
  return pets.firstWhere(
    (pet) => pet.id == currentId,
    orElse: () => pets.first,
  );
});

final currentPetRecordsProvider = Provider<List<PetRecord>>((ref) {
  final petId = ref.watch(currentPetIdProvider);
  final records = mockRecords.where((record) => record.petId == petId).toList();
  records.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
  return records;
});

final currentPetRemindersProvider = Provider<List<PetReminder>>((ref) {
  final petId = ref.watch(currentPetIdProvider);
  final reminders = mockReminders
      .where((reminder) => reminder.petId == petId)
      .toList();
  reminders.sort((a, b) => a.dueAt.compareTo(b.dueAt));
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
