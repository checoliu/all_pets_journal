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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

class TestReadyBootstrapController extends AppBootstrapController {
  @override
  AppBootstrapState build() => const AppBootstrapState.ready();
}

List<Override> seededPersistenceOverrides({
  PetRepository? petRepository,
  UserPreferenceRepository? preferenceRepository,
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
