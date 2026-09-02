import 'dart:async';
import 'dart:convert';

import 'package:all_pets_journal/core/network/api_client.dart';
import 'package:all_pets_journal/core/network/auth/auth_session.dart';
import 'package:all_pets_journal/core/network/auth/authenticated_api_client.dart';
import 'package:all_pets_journal/core/network/http_api_transport.dart';
import 'package:all_pets_journal/core/network/wan_chong_backend_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpApiTransport', () {
    test('GET 传递 headers 和 requestId，并保留响应正文与 headers', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          '{"pets":[{"id":"pet-1"}]}',
          200,
          headers: const {
            'content-type': 'application/json; charset=utf-8',
            'x-response-id': 'response-1',
          },
        );
      });
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: client,
      );

      final response = await transport.send(
        ApiRequest(
          method: ApiMethod.get,
          path: '/api/v1/pets',
          requestId: 'request-get',
          headers: const {'X-Client-Version': '1.0.0'},
        ),
      );

      expect(captured.method, 'GET');
      expect(captured.url, Uri.parse('https://backend.example/api/v1/pets'));
      expect(captured.headers['X-Client-Version'], '1.0.0');
      expect(captured.headers['X-Request-Id'], 'request-get');
      expect(response.statusCode, 200);
      expect(response.data, {
        'pets': [
          {'id': 'pet-1'},
        ],
      });
      expect(response.bodyText, '{"pets":[{"id":"pet-1"}]}');
      expect(utf8.decode(response.bodyBytes), response.bodyText);
      expect(response.headers['x-response-id'], 'response-1');
      expect(response.requestId, 'request-get');
    });

    for (final method in [ApiMethod.post, ApiMethod.patch, ApiMethod.delete]) {
      test('${method.name.toUpperCase()} 发送 JSON body', () async {
        late http.Request captured;
        final client = MockClient((request) async {
          captured = request;
          return http.Response(
            '{}',
            200,
            headers: const {'content-type': 'application/json'},
          );
        });
        final transport = HttpApiTransport(
          baseUri: Uri.parse('https://backend.example'),
          client: client,
        );

        await transport.send(
          ApiRequest(
            method: method,
            path: '/api/v1/pets/pet-1',
            requestId: 'request-${method.name}',
            jsonBody: const {'name': '小福'},
          ),
        );

        expect(captured.method, method.name.toUpperCase());
        expect(captured.headers['content-type'], contains('application/json'));
        expect(jsonDecode(captured.body), {'name': '小福'});
      });
    }

    test('204 返回空 data、text 和 bytes', () async {
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: MockClient((_) async => http.Response('', 204)),
      );

      final response = await transport.send(
        ApiRequest(
          method: ApiMethod.delete,
          path: '/api/v1/pets/pet-1',
          requestId: 'request-no-content',
        ),
      );

      expect(response.statusCode, 204);
      expect(response.data, isEmpty);
      expect(response.bodyText, isEmpty);
      expect(response.bodyBytes, isEmpty);
    });

    test('HTTP status 映射为现有 typed failure', () async {
      const cases = <int, ApiFailureKind>{
        400: ApiFailureKind.invalidResponse,
        401: ApiFailureKind.unauthorized,
        403: ApiFailureKind.invalidResponse,
        404: ApiFailureKind.invalidResponse,
        429: ApiFailureKind.rateLimited,
        500: ApiFailureKind.serverError,
      };

      for (final entry in cases.entries) {
        final transport = HttpApiTransport(
          baseUri: Uri.parse('https://backend.example'),
          client: MockClient(
            (_) async => http.Response(
              '{"code":"BACKEND_${entry.key}"}',
              entry.key,
              headers: const {'content-type': 'application/json'},
            ),
          ),
        );

        await expectLater(
          transport.send(
            ApiRequest(
              method: ApiMethod.get,
              path: '/api/v1/pets',
              requestId: 'request-${entry.key}',
            ),
          ),
          throwsA(
            isA<ApiException>()
                .having((error) => error.kind, 'kind', entry.value)
                .having(
                  (error) => error.requestId,
                  'requestId',
                  'request-${entry.key}',
                )
                .having((error) => error.code, 'code', 'BACKEND_${entry.key}'),
          ),
        );
      }
    });

    test('有限 timeout 映射为 typed timeout', () async {
      final never = Completer<http.Response>();
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: MockClient((_) => never.future),
        defaultTimeout: const Duration(milliseconds: 5),
      );

      await expectLater(
        transport.send(
          ApiRequest(
            method: ApiMethod.get,
            path: '/api/v1/pets',
            requestId: 'request-timeout',
          ),
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.kind, 'kind', ApiFailureKind.timeout)
              .having((error) => error.code, 'code', 'REQUEST_TIMEOUT'),
        ),
      );
    });

    test('ClientException 映射为 networkUnavailable', () async {
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: MockClient((_) async {
          throw http.ClientException('offline');
        }),
      );

      await expectLater(
        transport.send(
          ApiRequest(
            method: ApiMethod.get,
            path: '/api/v1/pets',
            requestId: 'request-offline',
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.kind,
            'kind',
            ApiFailureKind.networkUnavailable,
          ),
        ),
      );
    });

    test('声明为 JSON 的畸形响应映射为 invalidResponse', () async {
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: MockClient(
          (_) async => http.Response(
            'not-json',
            200,
            headers: const {'content-type': 'application/json'},
          ),
        ),
      );

      await expectLater(
        transport.send(
          ApiRequest(
            method: ApiMethod.get,
            path: '/api/v1/pets',
            requestId: 'request-malformed',
          ),
        ),
        throwsA(
          isA<ApiException>()
              .having(
                (error) => error.kind,
                'kind',
                ApiFailureKind.invalidResponse,
              )
              .having((error) => error.code, 'code', 'INVALID_JSON_RESPONSE'),
        ),
      );
    });

    test('安全日志只包含诊断字段，不包含凭据、正文或响应内容', () async {
      final logs = <ApiTransportLogEntry>[];
      final transport = HttpApiTransport(
        baseUri: Uri.parse('https://backend.example'),
        client: MockClient(
          (_) async => http.Response(
            '{"private":"response-secret"}',
            200,
            headers: const {'content-type': 'application/json'},
          ),
        ),
        logger: logs.add,
      );

      await transport.send(
        ApiRequest(
          method: ApiMethod.post,
          path: '/api/v1/pets',
          requestId: 'request-safe-log',
          headers: const {
            'Authorization': 'Bearer access-secret',
            'Cookie': 'refresh-token=refresh-secret',
          },
          jsonBody: const {
            'note': 'private-conversation',
            'photo': 'photo-bytes-secret',
          },
        ),
      );

      expect(logs, hasLength(1));
      expect(logs.single.requestId, 'request-safe-log');
      expect(logs.single.method, ApiMethod.post);
      expect(logs.single.path, '/api/v1/pets');
      expect(logs.single.statusCode, 200);
      final rendered = logs.single.toString();
      expect(rendered, isNot(contains('access-secret')));
      expect(rendered, isNot(contains('refresh-secret')));
      expect(rendered, isNot(contains('private-conversation')));
      expect(rendered, isNot(contains('photo-bytes-secret')));
      expect(rendered, isNot(contains('response-secret')));
    });
  });

  group('AuthenticatedApiClient refresh 上限', () {
    test('第一次 401 后刷新一次，第二次 401 直接返回 unauthorized', () async {
      final backend = _AlwaysUnauthorizedBackend();
      final sessions = _CountingSessionManager(expiredInitially: false);
      final client = AuthenticatedApiClient(
        backend: backend,
        sessions: sessions,
        clock: () => DateTime.utc(2026, 9, 3, 8),
      );

      await expectLater(
        client.send(
          ApiRequest(
            method: ApiMethod.get,
            path: '/api/v1/pets',
            requestId: 'request-double-401',
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (error) => error.kind,
            'kind',
            ApiFailureKind.unauthorized,
          ),
        ),
      );
      expect(sessions.refreshCalls, 1);
      expect(backend.calls, 2);
    });

    test('过期 token 已刷新后若收到 401，不会进行第二次刷新', () async {
      final backend = _AlwaysUnauthorizedBackend();
      final sessions = _CountingSessionManager(expiredInitially: true);
      final client = AuthenticatedApiClient(
        backend: backend,
        sessions: sessions,
        clock: () => DateTime.utc(2026, 9, 3, 8),
      );

      await expectLater(
        client.send(
          ApiRequest(
            method: ApiMethod.get,
            path: '/api/v1/pets',
            requestId: 'request-expired-then-401',
          ),
        ),
        throwsA(isA<ApiException>()),
      );
      expect(sessions.refreshCalls, 1);
      expect(backend.calls, 1);
    });
  });
}

class _AlwaysUnauthorizedBackend implements WanChongBackendClient {
  int calls = 0;

  @override
  WanChongBackendAvailability get availability =>
      WanChongBackendAvailability.configured;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    calls += 1;
    throw ApiException(
      kind: ApiFailureKind.unauthorized,
      code: 'TOKEN_EXPIRED',
      requestId: request.requestId,
      retryable: false,
    );
  }
}

class _CountingSessionManager implements AuthSessionManager {
  _CountingSessionManager({required this.expiredInitially});

  final bool expiredInitially;
  int refreshCalls = 0;

  @override
  Future<void> clear() async {}

  @override
  Future<AuthSession?> currentSession() async {
    return AuthSession(
      sessionId: 'session-local',
      accessToken: AccessToken(
        value: 'first-token',
        expiresAt: expiredInitially
            ? DateTime.utc(2026, 9, 3, 7)
            : DateTime.utc(2026, 9, 3, 9),
      ),
    );
  }

  @override
  Future<AuthSession?> refreshSession() async {
    refreshCalls += 1;
    return AuthSession(
      sessionId: 'session-local',
      accessToken: AccessToken(
        value: 'refreshed-token',
        expiresAt: DateTime.utc(2026, 9, 3, 10),
      ),
    );
  }
}
