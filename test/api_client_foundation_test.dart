import 'package:all_pets_journal/core/network/api_client.dart';
import 'package:all_pets_journal/core/network/auth/auth_session.dart';
import 'package:all_pets_journal/core/network/auth/authenticated_api_client.dart';
import 'package:all_pets_journal/core/network/network_providers.dart';
import 'package:all_pets_journal/core/network/wan_chong_backend_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiRequest', () {
    test('只接受稳定的相对 api v1 路径', () {
      expect(
        () => ApiRequest(
          method: ApiMethod.get,
          path: 'https://provider.example/v1/chat',
          requestId: 'request-absolute',
        ),
        throwsArgumentError,
      );
      expect(
        () => ApiRequest(
          method: ApiMethod.get,
          path: '/unversioned/pets',
          requestId: 'request-unversioned',
        ),
        throwsArgumentError,
      );
      expect(
        ApiRequest(
          method: ApiMethod.get,
          path: '/api/v1/pets',
          requestId: 'request-valid',
        ).path,
        '/api/v1/pets',
      );
    });

    test('诊断描述不会泄露 Authorization 或自定义凭据值', () {
      final request = ApiRequest(
        method: ApiMethod.post,
        path: '/api/v1/pets',
        requestId: 'request-safe-log',
        headers: const {
          'Authorization': 'Bearer must-not-appear',
          'X-Api-Key': 'also-must-not-appear',
        },
      );

      expect(request.safeDescription, contains('POST /api/v1/pets'));
      expect(request.safeDescription, contains('request-safe-log'));
      expect(request.safeDescription, isNot(contains('must-not-appear')));
      expect(request.safeDescription, isNot(contains('also-must-not-appear')));
    });
  });

  test('未配置 Backend client 返回 typed configuration failure', () async {
    const client = UnavailableWanChongBackendClient();
    final request = ApiRequest(
      method: ApiMethod.get,
      path: '/api/v1/pets',
      requestId: 'request-unavailable',
    );

    expect(client.availability, WanChongBackendAvailability.unavailable);
    await expectLater(
      client.send(request),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiFailureKind.configurationUnavailable,
        ),
      ),
    );
  });

  test('App 默认注入 unavailable backend 而不是伪造 transport', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(wanChongBackendClientProvider).availability,
      WanChongBackendAvailability.unavailable,
    );
  });

  test('认证 client 在 401 后只刷新一次并复用原 requestId', () async {
    final backend = _UnauthorizedOnceBackend();
    final sessions = _RefreshingSessionManager();
    final client = AuthenticatedApiClient(
      backend: backend,
      sessions: sessions,
      clock: () => DateTime.utc(2026, 9, 1, 8),
    );
    final request = ApiRequest(
      method: ApiMethod.get,
      path: '/api/v1/pets',
      requestId: 'request-retry-once',
    );

    final response = await client.send(request);

    expect(response.statusCode, 200);
    expect(sessions.refreshCalls, 1);
    expect(backend.requests, hasLength(2));
    expect(backend.requests.map((item) => item.requestId).toSet(), {
      'request-retry-once',
    });
    expect(backend.requests.map((item) => item.headers['Authorization']), [
      'Bearer first-access-token',
      'Bearer refreshed-access-token',
    ]);
  });

  test('AccessToken 的字符串表示不包含凭据正文', () {
    final token = AccessToken(
      value: 'sensitive-access-token',
      expiresAt: DateTime.utc(2026, 9, 1, 9),
    );

    expect(token.toString(), isNot(contains('sensitive-access-token')));
    expect(token.toString(), contains('<redacted>'));
  });

  test('status error mapper 产生稳定 typed failure', () {
    final rateLimited = ApiErrorMapper.fromStatusCode(
      statusCode: 429,
      requestId: 'request-rate-limit',
      retryAfter: const Duration(seconds: 30),
    );
    final payload = ApiErrorMapper.fromStatusCode(
      statusCode: 413,
      requestId: 'request-payload',
    );

    expect(rateLimited.kind, ApiFailureKind.rateLimited);
    expect(rateLimited.retryable, isTrue);
    expect(rateLimited.retryAfter, const Duration(seconds: 30));
    expect(payload.kind, ApiFailureKind.payloadTooLarge);
    expect(payload.retryable, isFalse);
  });
}

class _UnauthorizedOnceBackend implements WanChongBackendClient {
  final List<ApiRequest> requests = [];

  @override
  WanChongBackendAvailability get availability =>
      WanChongBackendAvailability.configured;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    requests.add(request);
    if (requests.length == 1) {
      throw const ApiException(
        kind: ApiFailureKind.unauthorized,
        code: 'TOKEN_EXPIRED',
        requestId: 'request-retry-once',
        retryable: true,
      );
    }
    return const ApiResponse(
      statusCode: 200,
      data: <String, Object?>{},
      requestId: 'request-retry-once',
    );
  }
}

class _RefreshingSessionManager implements AuthSessionManager {
  int refreshCalls = 0;

  @override
  Future<void> clear() async {}

  @override
  Future<AuthSession?> currentSession() async {
    return AuthSession(
      sessionId: 'session-local',
      accessToken: AccessToken(
        value: 'first-access-token',
        expiresAt: DateTime.utc(2026, 9, 1, 9),
      ),
    );
  }

  @override
  Future<AuthSession?> refreshSession() async {
    refreshCalls += 1;
    return AuthSession(
      sessionId: 'session-local',
      accessToken: AccessToken(
        value: 'refreshed-access-token',
        expiresAt: DateTime.utc(2026, 9, 1, 10),
      ),
    );
  }
}
