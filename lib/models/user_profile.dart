import 'weight_unit.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.weightUnitPreference,
  });

  final String id;
  final String displayName;
  final String email;
  final WeightUnitPreference weightUnitPreference;
}
