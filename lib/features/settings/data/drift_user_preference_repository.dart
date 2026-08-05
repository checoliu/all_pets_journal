import '../../../core/persistence/app_database.dart';
import '../../../core/persistence/database_exceptions.dart';
import '../../../core/persistence/mappers/user_preference_row_mapper.dart';
import '../../../models/user_preferences.dart';
import '../../../models/weight_unit.dart';
import 'user_preference_repository.dart';

class DriftUserPreferenceRepository implements UserPreferenceRepository {
  const DriftUserPreferenceRepository(this._database, this._mapper);

  final AppDatabase _database;
  final UserPreferenceRowMapper _mapper;

  @override
  Stream<UserPreferences> watchPreferences() {
    final query = _database.select(_database.userPreferenceEntries)
      ..where((table) => table.id.equals(defaultUserPreferencesId));
    return query.watchSingleOrNull().asyncMap((row) async {
      if (row != null) {
        return _mapper.fromRow(row);
      }
      return _ensurePreferences();
    });
  }

  @override
  Future<UserPreferences> getPreferences() => _ensurePreferences();

  @override
  Future<UserPreferences> updateCurrentPetId(String? petId) {
    return _update(
      (current) => current.copyWith(
        currentPetId: petId,
        clearCurrentPetId: petId == null,
      ),
    );
  }

  @override
  Future<UserPreferences> updateWeightUnitPreference(
    WeightUnitPreference preference,
  ) => _update((current) => current.copyWith(weightUnitPreference: preference));

  @override
  Future<UserPreferences> updateInAppReminders(bool enabled) =>
      _update((current) => current.copyWith(inAppRemindersEnabled: enabled));

  @override
  Future<UserPreferences> updateGentleMotion(bool enabled) =>
      _update((current) => current.copyWith(gentleMotionEnabled: enabled));

  @override
  Future<UserPreferences> resetPreferences() async {
    final defaults = UserPreferences.defaults();
    await _write(defaults);
    return defaults;
  }

  Future<UserPreferences> _ensurePreferences() async {
    final row =
        await (_database.select(_database.userPreferenceEntries)
              ..where((table) => table.id.equals(defaultUserPreferencesId)))
            .getSingleOrNull();
    if (row != null) {
      return _mapper.fromRow(row);
    }
    final defaults = UserPreferences.defaults();
    await _write(defaults);
    return defaults;
  }

  Future<UserPreferences> _update(
    UserPreferences Function(UserPreferences current) transform,
  ) async {
    final current = await _ensurePreferences();
    final updated = transform(
      current,
    ).copyWith(updatedAt: DateTime.now().toLocal());
    await _write(updated);
    return updated;
  }

  Future<void> _write(UserPreferences preferences) async {
    try {
      await _database
          .into(_database.userPreferenceEntries)
          .insertOnConflictUpdate(_mapper.toCompanion(preferences));
    } on Object catch (error) {
      throw RepositoryWriteException(
        code: 'preferences_write_failed',
        message: '偏好设置暂时无法保存',
        cause: error,
      );
    }
  }
}
