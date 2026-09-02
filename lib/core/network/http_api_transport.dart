import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_client.dart';
import 'wan_chong_backend_client.dart';

typedef ApiTransportLogger = void Function(ApiTransportLogEntry entry);

class ApiTransportLogEntry {
  const ApiTransportLogEntry({
    required this.requestId,
    required this.method,
    required this.path,
    required this.duration,
    this.statusCode,
    this.errorCode,
  });

  final String requestId;
  final ApiMethod method;
  final String path;
  final Duration duration;
  final int? statusCode;
  final String? errorCode;

  @override
  String toString() {
    return 'ApiTransportLogEntry(requestId: $requestId, '
        'method: ${method.name.toUpperCase()}, path: $path, '
        'statusCode: $statusCode, durationMs: ${duration.inMilliseconds}, '
        'errorCode: $errorCode)';
  }
}

class HttpApiTransport implements WanChongBackendClient {
  HttpApiTransport({
    required Uri baseUri,
    http.Client? client,
    this.defaultTimeout = const Duration(seconds: 20),
    this.logger,
  }) : _baseUri = _validateBaseUri(baseUri),
       _client = client ?? http.Client();

  final Uri _baseUri;
  final http.Client _client;
  final Duration defaultTimeout;
  final ApiTransportLogger? logger;

  @override
  WanChongBackendAvailability get availability =>
      WanChongBackendAvailability.configured;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    final stopwatch = Stopwatch()..start();
    int? statusCode;
    try {
      final response = await _send(
        request,
      ).timeout(request.timeout ?? defaultTimeout);
      statusCode = response.statusCode;
      final result = _mapResponse(response, request);
      _log(request, duration: stopwatch.elapsed, statusCode: statusCode);
      return result;
    } on TimeoutException {
      final exception = ApiException(
        kind: ApiFailureKind.timeout,
        code: 'REQUEST_TIMEOUT',
        requestId: request.requestId,
        retryable: true,
      );
      _log(
        request,
        duration: stopwatch.elapsed,
        statusCode: statusCode,
        errorCode: exception.code,
      );
      throw exception;
    } on http.ClientException {
      final exception = ApiException(
        kind: ApiFailureKind.networkUnavailable,
        code: 'NETWORK_UNAVAILABLE',
        requestId: request.requestId,
        retryable: true,
      );
      _log(
        request,
        duration: stopwatch.elapsed,
        statusCode: statusCode,
        errorCode: exception.code,
      );
      throw exception;
    } on ApiException catch (exception) {
      _log(
        request,
        duration: stopwatch.elapsed,
        statusCode: statusCode,
        errorCode: exception.code,
      );
      rethrow;
    }
  }

  Future<http.Response> _send(ApiRequest request) async {
    final httpRequest = http.Request(
      request.method.name.toUpperCase(),
      _baseUri.resolve(request.path),
    );
    httpRequest.headers.addAll(request.headers);
    httpRequest.headers.removeWhere(
      (name, _) => name.toLowerCase() == 'x-request-id',
    );
    httpRequest.headers['X-Request-Id'] = request.requestId;
    httpRequest.headers.putIfAbsent('Accept', () => 'application/json');

    if (request.jsonBody != null) {
      httpRequest.headers['Content-Type'] = 'application/json; charset=utf-8';
      httpRequest.bodyBytes = utf8.encode(jsonEncode(request.jsonBody));
    }

    final streamed = await _client.send(httpRequest);
    return http.Response.fromStream(streamed);
  }

  ApiResponse _mapResponse(http.Response response, ApiRequest request) {
    final bodyText = response.body;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errorData = _tryDecodeJsonObject(bodyText);
      throw ApiErrorMapper.fromStatusCode(
        statusCode: response.statusCode,
        requestId: request.requestId,
        backendCode: errorData?['code'] is String
            ? errorData!['code']! as String
            : null,
        retryAfter: _parseRetryAfter(response.headers['retry-after']),
      );
    }

    final data = bodyText.isEmpty
        ? const <String, Object?>{}
        : _decodeSuccessBody(response, request);
    return ApiResponse(
      statusCode: response.statusCode,
      data: data,
      requestId: request.requestId,
      bodyBytes: response.bodyBytes,
      bodyText: bodyText,
      headers: Map.unmodifiable(response.headers),
    );
  }

  Map<String, Object?> _decodeSuccessBody(
    http.Response response,
    ApiRequest request,
  ) {
    if (!_isJson(response.headers['content-type'])) {
      return const {};
    }
    final decoded = _tryDecodeJsonObject(response.body);
    if (decoded != null) {
      return decoded;
    }
    throw ApiException(
      kind: ApiFailureKind.invalidResponse,
      code: 'INVALID_JSON_RESPONSE',
      requestId: request.requestId,
      retryable: false,
    );
  }

  Map<String, Object?>? _tryDecodeJsonObject(String body) {
    if (body.isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, Object?>) {
        return decoded;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  bool _isJson(String? contentType) {
    if (contentType == null) {
      return false;
    }
    final normalized = contentType.toLowerCase();
    return normalized.contains('application/json') ||
        normalized.contains('+json');
  }

  Duration? _parseRetryAfter(String? value) {
    final seconds = int.tryParse(value ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }

  void _log(
    ApiRequest request, {
    required Duration duration,
    int? statusCode,
    String? errorCode,
  }) {
    logger?.call(
      ApiTransportLogEntry(
        requestId: request.requestId,
        method: request.method,
        path: request.path,
        duration: duration,
        statusCode: statusCode,
        errorCode: errorCode,
      ),
    );
  }

  static Uri _validateBaseUri(Uri value) {
    if (!value.hasScheme ||
        !value.hasAuthority ||
        (value.scheme != 'https' && value.scheme != 'http')) {
      throw ArgumentError.value(
        value,
        'baseUri',
        'Backend base URI must be an absolute HTTP(S) URI.',
      );
    }
    return value;
  }
}
