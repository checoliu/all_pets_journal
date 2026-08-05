import 'dart:async';

import '../../../models/user_preferences.dart';
import '../../../models/weight_unit.dart';
import 'user_preference_repository.dart';

class InMemoryUserPreferenceRepository implements UserPreferenceRepository {
  InMemoryUserPreferenceRepository({UserPreferences? initial})
    : _preferences = initial ?? UserPreferences.defaults();

  UserPreferences _preferences;
  final StreamController<UserPreferences> _changes =
      StreamController<UserPreferences>.broadcast();

  @override
  Stream<UserPreferences> watchPreferences() async* {
    yield _preferences;
    yield* _changes.stream;
  }

  @override
  Future<UserPreferences> getPreferences() async => _preferences;

  @override
  Future<UserPreferences> updateCurrentPetId(String? petId) => _update(
    _preferences.copyWith(
      currentPetId: petId,
      clearCurrentPetId: petId == null,
    ),
  );

  @override
  Future<UserPreferences> updateWeightUnitPreference(
    WeightUnitPreference preference,
  ) => _update(_preferences.copyWith(weightUnitPreference: preference));

  @override
  Future<UserPreferences> updateInAppReminders(bool enabled) =>
      _update(_preferences.copyWith(inAppRemindersEnabled: enabled));

  @override
  Future<UserPreferences> updateGentleMotion(bool enabled) =>
      _update(_preferences.copyWith(gentleMotionEnabled: enabled));

  @override
  Future<UserPreferences> resetPreferences() =>
      _update(UserPreferences.defaults());

  Future<void> close() => _changes.close();

  Future<UserPreferences> _update(UserPreferences preferences) async {
    _preferences = preferences.copyWith(updatedAt: DateTime.now().toLocal());
    _changes.add(_preferences);
    return _preferences;
  }
}
