import '../../../core/network/api_client.dart';
import '../domain/ai_chat_models.dart';
import '../domain/xiaowan_attachment_draft.dart';

enum XiaowanAttachmentUploadAvailability { unavailable, configured }

abstract interface class XiaowanAttachmentUploader {
  XiaowanAttachmentUploadAvailability get availability;

  Future<AiAttachmentReference> upload(
    XiaowanAttachmentDraft draft, {
    required String requestId,
  });
}

class UnavailableXiaowanAttachmentUploader
    implements XiaowanAttachmentUploader {
  const UnavailableXiaowanAttachmentUploader();

  @override
  XiaowanAttachmentUploadAvailability get availability =>
      XiaowanAttachmentUploadAvailability.unavailable;

  @override
  Future<AiAttachmentReference> upload(
    XiaowanAttachmentDraft draft, {
    required String requestId,
  }) async {
    throw ApiException(
      kind: ApiFailureKind.configurationUnavailable,
      code: 'MEDIA_UPLOAD_NOT_CONFIGURED',
      requestId: requestId,
      retryable: false,
    );
  }
}
