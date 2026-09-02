import 'api_client.dart';

enum WanChongBackendAvailability { unavailable, configured }

abstract interface class WanChongBackendClient implements ApiClient {
  WanChongBackendAvailability get availability;
}

class UnavailableWanChongBackendClient implements WanChongBackendClient {
  const UnavailableWanChongBackendClient();

  @override
  WanChongBackendAvailability get availability =>
      WanChongBackendAvailability.unavailable;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    throw ApiException(
      kind: ApiFailureKind.configurationUnavailable,
      code: 'BACKEND_NOT_CONFIGURED',
      requestId: request.requestId,
      retryable: false,
    );
  }
}
