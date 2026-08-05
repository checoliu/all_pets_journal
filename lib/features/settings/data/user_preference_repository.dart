import '../../../models/user_preferences.dart';
import '../../../models/weight_unit.dart';

abstract interface class UserPreferenceRepository {
  Stream<UserPreferences> watchPreferences();

  Future<UserPreferences> getPreferences();

  Future<UserPreferences> updateCurrentPetId(String? petId);

  Future<UserPreferences> updateWeightUnitPreference(
    WeightUnitPreference preference,
  );

  Future<UserPreferences> updateInAppReminders(bool enabled);

  Future<UserPreferences> updateGentleMotion(bool enabled);

  Future<UserPreferences> resetPreferences();
}
