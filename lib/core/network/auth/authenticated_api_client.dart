import '../api_client.dart';
import '../wan_chong_backend_client.dart';
import 'auth_session.dart';

class AuthenticatedApiClient implements ApiClient {
  factory AuthenticatedApiClient({
    required WanChongBackendClient backend,
    required AuthSessionManager sessions,
    DateTime Function()? clock,
  }) {
    return AuthenticatedApiClient._(backend, sessions, clock ?? DateTime.now);
  }

  AuthenticatedApiClient._(this._backend, this._sessions, this._clock);

  final WanChongBackendClient _backend;
  final AuthSessionManager _sessions;
  final DateTime Function() _clock;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    var session = await _sessions.currentSession();
    var refreshedOnce = false;
    if (session == null) {
      throw _unauthorized(request, 'AUTH_SESSION_MISSING');
    }

    if (session.accessToken.isExpiredAt(_clock())) {
      session = await _sessions.refreshSession();
      refreshedOnce = true;
      if (session == null) {
        await _sessions.clear();
        throw _unauthorized(request, 'AUTH_REFRESH_FAILED');
      }
    }

    try {
      return await _backend.send(_authorize(request, session));
    } on ApiException catch (error) {
      if (error.kind != ApiFailureKind.unauthorized) {
        rethrow;
      }
      if (refreshedOnce) {
        rethrow;
      }
    }

    final refreshed = await _sessions.refreshSession();
    if (refreshed == null) {
      await _sessions.clear();
      throw _unauthorized(request, 'AUTH_REFRESH_FAILED');
    }
    return _backend.send(_authorize(request, refreshed));
  }

  ApiRequest _authorize(ApiRequest request, AuthSession session) {
    return request.withHeaders({
      'Authorization': 'Bearer ${session.accessToken.value}',
    });
  }

  ApiException _unauthorized(ApiRequest request, String code) {
    return ApiException(
      kind: ApiFailureKind.unauthorized,
      code: code,
      requestId: request.requestId,
      retryable: false,
    );
  }
}
