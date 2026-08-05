import '../../../models/user_preferences.dart';
import '../../../models/weight_unit.dart';
import '../app_database.dart';
import '../persistence_diagnostics.dart';

class UserPreferenceRowMapper {
  const UserPreferenceRowMapper({
    this.onDiagnostic = ignorePersistenceDiagnostic,
  });

  final PersistenceDiagnosticSink onDiagnostic;

  UserPreferences fromRow(UserPreferenceRow row) {
    return UserPreferences(
      id: row.id,
      currentPetId: row.currentPetId,
      weightUnitPreference: _decodePreference(row.weightUnitPreference, row.id),
      inAppRemindersEnabled: row.inAppRemindersEnabled,
      gentleMotionEnabled: row.gentleMotionEnabled,
      createdAt: row.createdAt.toLocal(),
      updatedAt: row.updatedAt.toLocal(),
    );
  }

  UserPreferenceRow toRow(UserPreferences preferences) {
    return UserPreferenceRow(
      id: preferences.id,
      currentPetId: preferences.currentPetId,
      weightUnitPreference: _encodePreference(preferences.weightUnitPreference),
      inAppRemindersEnabled: preferences.inAppRemindersEnabled,
      gentleMotionEnabled: preferences.gentleMotionEnabled,
      createdAt: preferences.createdAt.toUtc(),
      updatedAt: preferences.updatedAt.toUtc(),
    );
  }

  UserPreferenceEntriesCompanion toCompanion(UserPreferences preferences) {
    return toRow(preferences).toCompanion(false);
  }

  WeightUnitPreference _decodePreference(String value, String entityId) {
    final result = switch (value) {
      'by_pet' => WeightUnitPreference.byPet,
      'kg' => WeightUnitPreference.kg,
      'g' => WeightUnitPreference.g,
      _ => null,
    };
    if (result != null) {
      return result;
    }
    onDiagnostic(
      PersistenceDiagnostic(
        code: PersistenceDiagnosticCode.unknownWeightUnitPreference,
        entityType: 'user_preferences',
        entityId: entityId,
      ),
    );
    return WeightUnitPreference.byPet;
  }

  static String _encodePreference(WeightUnitPreference preference) =>
      switch (preference) {
        WeightUnitPreference.byPet => 'by_pet',
        WeightUnitPreference.kg => 'kg',
        WeightUnitPreference.g => 'g',
      };
}
