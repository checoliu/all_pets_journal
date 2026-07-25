class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    required this.timezone,
    required this.weightUnit,
  });

  final String id;
  final String displayName;
  final String email;
  final String timezone;
  final String weightUnit;
}
