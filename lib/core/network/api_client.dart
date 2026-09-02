enum ApiMethod { get, post, patch, delete }

enum ApiFailureKind {
  configurationUnavailable,
  networkUnavailable,
  timeout,
  unauthorized,
  payloadTooLarge,
  unsupportedMedia,
  rateLimited,
  backendUnavailable,
  serverError,
  invalidResponse,
  unknown,
}

abstract interface class ApiClient {
  Future<ApiResponse> send(ApiRequest request);
}

class ApiRequest {
  ApiRequest({
    required this.method,
    required this.path,
    required this.requestId,
    this.headers = const {},
    this.jsonBody,
    this.timeout,
  }) {
    final uri = Uri.tryParse(path);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        !(path == '/api/v1' || path.startsWith('/api/v1/'))) {
      throw ArgumentError.value(
        path,
        'path',
        'API path must be a relative /api/v1 path.',
      );
    }
    if (requestId.trim().isEmpty) {
      throw ArgumentError.value(
        requestId,
        'requestId',
        'Request id must not be empty.',
      );
    }
  }

  final ApiMethod method;
  final String path;
  final String requestId;
  final Map<String, String> headers;
  final Map<String, Object?>? jsonBody;
  final Duration? timeout;

  String get safeDescription =>
      '${method.name.toUpperCase()} $path (requestId: $requestId)';

  ApiRequest withHeaders(Map<String, String> additionalHeaders) {
    return ApiRequest(
      method: method,
      path: path,
      requestId: requestId,
      headers: {...headers, ...additionalHeaders},
      jsonBody: jsonBody,
      timeout: timeout,
    );
  }
}

class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    required this.data,
    required this.requestId,
    this.bodyBytes = const [],
    this.bodyText = '',
    this.headers = const {},
  });

  final int statusCode;
  final Map<String, Object?> data;
  final String requestId;
  final List<int> bodyBytes;
  final String bodyText;
  final Map<String, String> headers;
}

class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.code,
    required this.requestId,
    required this.retryable,
    this.retryAfter,
  });

  final ApiFailureKind kind;
  final String code;
  final String requestId;
  final bool retryable;
  final Duration? retryAfter;

  @override
  String toString() {
    return 'ApiException(kind: ${kind.name}, code: $code, '
        'requestId: $requestId, retryable: $retryable)';
  }
}

class ApiErrorMapper {
  const ApiErrorMapper._();

  static ApiException fromStatusCode({
    required int statusCode,
    required String requestId,
    String? backendCode,
    Duration? retryAfter,
  }) {
    final kind = switch (statusCode) {
      401 => ApiFailureKind.unauthorized,
      408 => ApiFailureKind.timeout,
      413 => ApiFailureKind.payloadTooLarge,
      415 => ApiFailureKind.unsupportedMedia,
      429 => ApiFailureKind.rateLimited,
      502 || 503 || 504 => ApiFailureKind.backendUnavailable,
      >= 500 => ApiFailureKind.serverError,
      _ => ApiFailureKind.invalidResponse,
    };
    return ApiException(
      kind: kind,
      code: backendCode ?? 'HTTP_STATUS_$statusCode',
      requestId: requestId,
      retryable: switch (kind) {
        ApiFailureKind.timeout ||
        ApiFailureKind.rateLimited ||
        ApiFailureKind.backendUnavailable ||
        ApiFailureKind.serverError => true,
        _ => false,
      },
      retryAfter: retryAfter,
    );
  }
}
