class AccessToken {
  const AccessToken({required this.value, required this.expiresAt});

  final String value;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime instant) => !expiresAt.isAfter(instant);

  @override
  String toString() => 'AccessToken(value: <redacted>, expiresAt: $expiresAt)';
}

class AuthSession {
  const AuthSession({required this.sessionId, required this.accessToken});

  final String sessionId;
  final AccessToken accessToken;

  @override
  String toString() =>
      'AuthSession(sessionId: <redacted>, accessToken: $accessToken)';
}

abstract interface class AuthSessionManager {
  Future<AuthSession?> currentSession();

  Future<AuthSession?> refreshSession();

  Future<void> clear();
}
