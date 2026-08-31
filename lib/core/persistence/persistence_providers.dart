import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/pets/data/drift_pet_repository.dart';
import '../../features/pets/data/drift_media_asset_repository.dart';
import '../../features/pets/data/media_asset_repository.dart';
import '../../features/pets/data/pet_repository.dart';
import '../../features/pets/media/media_storage_service.dart';
import '../../features/pets/media/media_storage_service_factory.dart';
import '../../features/pets/media/pending_pet_photo.dart';
import '../../features/pets/media/pet_photo_picker_provider.dart';
import '../../features/pets/services/pet_photo_action_service.dart';
import '../../features/pets/services/pet_media_service.dart';
import '../../features/settings/data/drift_user_preference_repository.dart';
import '../../features/settings/data/user_preference_repository.dart';
import '../../models/pet.dart';
import '../../models/user_preferences.dart';
import '../../models/weight_unit.dart';
import 'app_database.dart';
import 'bootstrap/app_bootstrap_controller.dart';
import 'database_backup_service.dart';
import 'database_constants.dart';
import 'id_generator.dart';
import 'local_actor_identity_service.dart';
import 'mappers/pet_row_mapper.dart';
import 'mappers/user_preference_row_mapper.dart';
import 'repositories/app_metadata_repository.dart';
import '../../features/pets/services/pet_lifecycle_service.dart';
import 'web_database_storage_diagnostics.dart';

export 'bootstrap/app_bootstrap_controller.dart' show appBootstrapProvider;

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.defaults();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final databaseBackupServiceProvider = Provider<DatabaseBackupService>((ref) {
  return defaultDatabaseBackupService;
});

final webDatabaseStorageDiagnosticsProvider =
    Provider<WebDatabaseStorageDiagnostics>((ref) {
      return webDatabaseStorageDiagnostics;
    });

final petRowMapperProvider = Provider<PetRowMapper>((ref) {
  return const PetRowMapper();
});

final userPreferenceRowMapperProvider = Provider<UserPreferenceRowMapper>((
  ref,
) {
  return const UserPreferenceRowMapper();
});

final petRepositoryProvider = Provider<PetRepository>((ref) {
  return DriftPetRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(petRowMapperProvider),
  );
});

final mediaAssetRepositoryProvider = Provider<MediaAssetRepository>((ref) {
  return DriftMediaAssetRepository(ref.watch(appDatabaseProvider));
});

final mediaStorageServiceProvider = Provider<MediaStorageService>((ref) {
  return createMediaStorageService();
});

final petMediaServiceProvider = Provider<PetMediaService>((ref) {
  return PetMediaService(
    petRepository: ref.watch(petRepositoryProvider),
    mediaAssetRepository: ref.watch(mediaAssetRepositoryProvider),
    mediaStorage: ref.watch(mediaStorageServiceProvider),
    createMediaId: () => ref.read(idGeneratorProvider).next('media'),
  );
});

final petPhotoActionServiceProvider = Provider<PetPhotoActionService>((ref) {
  return PetPhotoActionService(
    ref.watch(petPhotoPickerProvider),
    ref.watch(petMediaServiceProvider),
    (scope) => ref.read(idGeneratorProvider).next(scope),
  );
});

final petAvatarBytesProvider = FutureProvider.family<Uint8List?, String?>((
  ref,
  mediaId,
) async {
  if (mediaId == null) return null;
  final asset = await ref.watch(mediaAssetRepositoryProvider).getById(mediaId);
  if (asset == null) return null;
  return ref.watch(mediaStorageServiceProvider).read(asset.localStorageKey);
});

final userPreferenceRepositoryProvider = Provider<UserPreferenceRepository>((
  ref,
) {
  return DriftUserPreferenceRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(userPreferenceRowMapperProvider),
  );
});

final appMetadataRepositoryProvider = Provider<AppMetadataRepository>((ref) {
  return AppMetadataRepository(ref.watch(appDatabaseProvider));
});

final localActorIdentityServiceProvider = Provider<LocalActorIdentityService>((
  ref,
) {
  return LocalActorIdentityService(ref.watch(appMetadataRepositoryProvider));
});

final petLifecycleServiceProvider = Provider<PetLifecycleService>((ref) {
  return PetLifecycleService(
    ref.watch(appDatabaseProvider),
    ref.watch(localActorIdentityServiceProvider),
  );
});

final firstLaunchCompletionWriterProvider = Provider<Future<void> Function()>((
  ref,
) {
  return () => ref
      .read(appMetadataRepositoryProvider)
      .setBool(metadataFirstLaunchCompleted, true);
});

final idGeneratorProvider = Provider<IdGenerator>((ref) => IdGenerator());

final petsProvider = StreamProvider<List<Pet>>((ref) {
  return ref.watch(petRepositoryProvider).watchAllPets();
});

final petByIdProvider = FutureProvider.family<Pet?, String>((ref, petId) {
  return ref.watch(petRepositoryProvider).getPetById(petId);
});

final userPreferencesProvider = StreamProvider<UserPreferences>((ref) {
  return ref.watch(userPreferenceRepositoryProvider).watchPreferences();
});

final currentPetIdProvider = Provider<String?>((ref) {
  return ref.watch(userPreferencesProvider).value?.currentPetId;
});

final currentPetProvider = Provider<Pet?>((ref) {
  final pets = ref.watch(petsProvider).value ?? const <Pet>[];
  if (pets.isEmpty) {
    return null;
  }
  final currentId = ref.watch(currentPetIdProvider);
  return pets.firstWhere(
    (pet) => pet.id == currentId,
    orElse: () => pets.first,
  );
});

final weightUnitPreferenceProvider = Provider<WeightUnitPreference>((ref) {
  return ref.watch(userPreferencesProvider).value?.weightUnitPreference ??
      WeightUnitPreference.byPet;
});

final inAppRemindersEnabledProvider = Provider<bool>((ref) {
  return ref.watch(userPreferencesProvider).value?.inAppRemindersEnabled ??
      true;
});

final gentleMotionEnabledProvider = Provider<bool>((ref) {
  return ref.watch(userPreferencesProvider).value?.gentleMotionEnabled ?? true;
});

class PetMutationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Pet> createPet({
    required Pet pet,
    required String operationId,
    required bool setAsCurrent,
    PendingPetPhoto? photo,
  }) async {
    if (state.isLoading) {
      throw StateError('宠物档案正在保存');
    }
    state = const AsyncLoading();
    try {
      final created = photo == null
          ? await ref
                .read(petRepositoryProvider)
                .createPet(operationId: operationId, pet: pet)
          : (await ref
                    .read(petMediaServiceProvider)
                    .createPet(
                      operationId: operationId,
                      pet: pet,
                      photo: photo,
                    ))
                .pet;
      if (setAsCurrent) {
        await ref
            .read(userPreferenceRepositoryProvider)
            .updateCurrentPetId(created.id);
      }
      await ref.read(firstLaunchCompletionWriterProvider)();
      state = const AsyncData(null);
      await ref.read(appBootstrapProvider.notifier).refreshAfterDataChange();
      return created;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<Pet> updatePet({
    required Pet pet,
    required String operationId,
    PendingPetPhoto? replacementPhoto,
    bool removePhoto = false,
  }) async {
    if (state.isLoading) {
      throw StateError('宠物档案正在保存');
    }
    state = const AsyncLoading();
    try {
      final updated = replacementPhoto == null && !removePhoto
          ? await ref
                .read(petRepositoryProvider)
                .updatePet(operationId: operationId, pet: pet)
          : (await ref
                    .read(petMediaServiceProvider)
                    .updatePet(
                      operationId: operationId,
                      pet: pet,
                      replacementPhoto: replacementPhoto,
                      removePhoto: removePhoto,
                    ))
                .pet;
      state = const AsyncData(null);
      return updated;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deletePet({
    required String id,
    required String operationId,
  }) async {
    if (state.isLoading) {
      throw StateError('宠物档案正在处理');
    }
    state = const AsyncLoading();
    try {
      await ref
          .read(petLifecycleServiceProvider)
          .deletePet(petId: id, operationId: operationId);
      state = const AsyncData(null);
      await ref.read(appBootstrapProvider.notifier).refreshAfterDataChange();
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> deletePets({
    required Set<String> ids,
    required String operationId,
  }) async {
    if (ids.isEmpty) return;
    if (state.isLoading) {
      throw StateError('宠物档案正在处理');
    }
    state = const AsyncLoading();
    try {
      await ref
          .read(petLifecycleServiceProvider)
          .deletePets(petIds: ids, operationId: operationId);
      state = const AsyncData(null);
      await ref.read(appBootstrapProvider.notifier).refreshAfterDataChange();
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> selectPet(String petId) async {
    final pet = await ref.read(petRepositoryProvider).getPetById(petId);
    if (pet == null) {
      throw StateError('未找到这只宠物');
    }
    await ref.read(userPreferenceRepositoryProvider).updateCurrentPetId(petId);
  }
}

final petMutationProvider = AsyncNotifierProvider<PetMutationController, void>(
  PetMutationController.new,
);

class UserPreferenceController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> selectWeightUnit(WeightUnitPreference preference) {
    return _write(
      () => ref
          .read(userPreferenceRepositoryProvider)
          .updateWeightUnitPreference(preference),
    );
  }

  Future<void> setInAppReminders(bool enabled) {
    return _write(
      () => ref
          .read(userPreferenceRepositoryProvider)
          .updateInAppReminders(enabled),
    );
  }

  Future<void> setGentleMotion(bool enabled) {
    return _write(
      () => ref
          .read(userPreferenceRepositoryProvider)
          .updateGentleMotion(enabled),
    );
  }

  Future<void> _write(Future<UserPreferences> Function() operation) async {
    if (state.isLoading) {
      return;
    }
    state = const AsyncLoading();
    try {
      await operation();
      state = const AsyncData(null);
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }
}

final userPreferenceControllerProvider =
    AsyncNotifierProvider<UserPreferenceController, void>(
      UserPreferenceController.new,
    );
