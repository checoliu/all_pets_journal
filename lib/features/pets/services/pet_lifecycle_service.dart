import 'package:drift/drift.dart';

import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/local_actor_identity_service.dart';
import '../../../core/persistence/mappers/d2_time.dart';

class PetLifecycleService {
  const PetLifecycleService(this.database, this.actor);
  final AppDatabase database;
  final LocalActorIdentityService actor;

  Future<void> deletePet({
    required String petId,
    required String operationId,
    DateTime? at,
  }) => database.transaction(() async {
    final now = normalizeToSecond(at ?? DateTime.now());
    final localActorId = await actor.getOrCreate();
    final changed =
        await (database.update(
          database.pets,
        )..where((t) => t.id.equals(petId) & t.deletedAt.isNull())).write(
          PetsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            operationId: Value(operationId),
          ),
        );
    if (changed == 0) return;
    await (database.update(
      database.reminders,
    )..where((t) => t.petId.equals(petId) & t.deletedAt.isNull())).write(
      RemindersCompanion(
        isEnabled: const Value(false),
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    await (database.update(
      database.careTasks,
    )..where((t) => t.petId.equals(petId) & t.status.equals('pending'))).write(
      CareTasksCompanion(
        status: const Value('cancelled'),
        resolvedByLocalActorId: Value(localActorId),
        resolvedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
    final preferences = await database
        .select(database.userPreferenceEntries)
        .getSingleOrNull();
    if (preferences?.currentPetId == petId) {
      final nextPet =
          await (database.select(database.pets)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      await (database.update(
        database.userPreferenceEntries,
      )..where((t) => t.id.equals(preferences!.id))).write(
        UserPreferenceEntriesCompanion(
          currentPetId: Value(nextPet?.id),
          updatedAt: Value(now),
        ),
      );
    }
  });
}
