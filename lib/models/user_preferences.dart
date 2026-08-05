import 'weight_unit.dart';

const defaultUserPreferencesId = 'local-user-preferences';

class UserPreferences {
  const UserPreferences({
    required this.id,
    required this.weightUnitPreference,
    required this.inAppRemindersEnabled,
    required this.gentleMotionEnabled,
    required this.createdAt,
    required this.updatedAt,
    this.currentPetId,
  });

  factory UserPreferences.defaults({DateTime? now}) {
    final timestamp = (now ?? DateTime.now().toLocal()).toLocal();
    return UserPreferences(
      id: defaultUserPreferencesId,
      weightUnitPreference: WeightUnitPreference.byPet,
      inAppRemindersEnabled: true,
      gentleMotionEnabled: true,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  final String id;
  final String? currentPetId;
  final WeightUnitPreference weightUnitPreference;
  final bool inAppRemindersEnabled;
  final bool gentleMotionEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserPreferences copyWith({
    String? currentPetId,
    bool clearCurrentPetId = false,
    WeightUnitPreference? weightUnitPreference,
    bool? inAppRemindersEnabled,
    bool? gentleMotionEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserPreferences(
      id: id,
      currentPetId: clearCurrentPetId
          ? null
          : currentPetId ?? this.currentPetId,
      weightUnitPreference: weightUnitPreference ?? this.weightUnitPreference,
      inAppRemindersEnabled:
          inAppRemindersEnabled ?? this.inAppRemindersEnabled,
      gentleMotionEnabled: gentleMotionEnabled ?? this.gentleMotionEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
