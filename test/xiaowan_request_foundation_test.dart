import 'dart:async';
import 'dart:typed_data';

import 'package:all_pets_journal/core/network/api_client.dart';
import 'package:all_pets_journal/features/ai/controllers/xiaowan_conversation_controller.dart';
import 'package:all_pets_journal/features/ai/domain/ai_chat_models.dart';
import 'package:all_pets_journal/features/ai/domain/xiaowan_attachment_draft.dart';
import 'package:all_pets_journal/features/ai/services/ai_creative_service.dart';
import 'package:all_pets_journal/features/ai/services/unavailable_ai_creative_service.dart';
import 'package:all_pets_journal/features/ai/services/xiaowan_attachment_uploader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('request contract 支持 text-only、image-only 与 text+image', () {
    final textOnly = _request(message: '记录今天的日常');
    final imageOnly = _request(attachments: const [_uploadedImage]);
    final combined = _request(
      message: '看看这张照片',
      attachments: const [_uploadedImage],
    );

    expect(textOnly.hasContent, isTrue);
    expect(imageOnly.hasContent, isTrue);
    expect(combined.hasContent, isTrue);
    expect(_request().hasContent, isFalse);
  });

  test('本页图片草稿与后端 attachment reference 是不同类型', () {
    final draft = _draft();

    expect(draft, isA<XiaowanAttachmentDraft>());
    expect(draft, isNot(isA<AiAttachmentReference>()));
    expect(_uploadedImage.mediaId, 'media-server-1');
  });

  test('默认 unavailable controller 不发送、不上传也不创建假消息', () async {
    final controller = XiaowanConversationController(
      service: const UnavailableAiCreativeService(),
      attachmentUploader: const UnavailableXiaowanAttachmentUploader(),
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);

    controller.updateDraft(text: '想和小万聊聊');
    expect(controller.state.phase, XiaowanConversationPhase.unavailable);
    expect(controller.canSubmit, isFalse);

    await controller.submit();

    expect(controller.state.messages, isEmpty);
    expect(controller.state.draftText, '想和小万聊聊');
  });

  test('configured service 只创建一条用户消息并消费真实 stream', () async {
    final service = _CompletingService();
    final controller = XiaowanConversationController(
      service: service,
      attachmentUploader: const UnavailableXiaowanAttachmentUploader(),
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(text: '写一小段旁白');

    await controller.submit();

    expect(service.calls, 1);
    expect(controller.state.phase, XiaowanConversationPhase.completed);
    expect(controller.state.messages, hasLength(2));
    expect(controller.state.messages.first.role, AiChatRole.user);
    expect(controller.state.messages.last.role, AiChatRole.assistant);
    expect(controller.state.messages.last.content, '这是服务返回的内容');
    expect(controller.state.draftText, isEmpty);
  });

  test('attachment 必须先通过 uploader 转成 opaque media reference', () async {
    final service = _CompletingService();
    final uploader = _RecordingUploader();
    final controller = XiaowanConversationController(
      service: service,
      attachmentUploader: uploader,
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(attachment: _draft());

    await controller.submit();

    expect(uploader.calls, 1);
    expect(service.requests.single.attachments, const [_uploadedImage]);
    expect(service.requests.single.userMessage, isEmpty);
  });

  test('多张本页草稿依次转为后端引用且不丢失顺序', () async {
    final service = _CompletingService();
    final uploader = _RecordingUploader();
    final controller = XiaowanConversationController(
      service: service,
      attachmentUploader: uploader,
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(attachments: [_draft(), _draft()]);

    await controller.submit();

    expect(uploader.calls, 2);
    expect(service.requests.single.attachments, hasLength(2));
    expect(controller.state.draftAttachments, isEmpty);
  });

  test('失败后的显式 retry 复用 request 且不重复用户消息', () async {
    final service = _FailThenCompleteService();
    final ids = _Ids();
    final controller = XiaowanConversationController(
      service: service,
      attachmentUploader: const UnavailableXiaowanAttachmentUploader(),
      idGenerator: ids.next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(text: '帮我整理一下');

    await controller.submit();
    expect(controller.state.phase, XiaowanConversationPhase.failed);
    expect(controller.state.messages, hasLength(1));
    final firstRequestId = service.requests.single.requestId;

    await controller.retry();

    expect(service.calls, 2);
    expect(service.requests.map((request) => request.requestId).toSet(), {
      firstRequestId,
    });
    expect(
      controller.state.messages.where((item) => item.role == AiChatRole.user),
      hasLength(1),
    );
    expect(controller.state.phase, XiaowanConversationPhase.completed);
  });

  test('上传失败后的 retry 复用 upload requestId 且只创建一条消息', () async {
    final service = _CompletingService();
    final uploader = _FailUploadOnceUploader();
    final controller = XiaowanConversationController(
      service: service,
      attachmentUploader: uploader,
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(attachment: _draft());

    await controller.submit();
    expect(controller.state.phase, XiaowanConversationPhase.failed);
    expect(controller.state.messages, isEmpty);

    await controller.retry();

    expect(uploader.requestIds, hasLength(2));
    expect(uploader.requestIds.toSet(), hasLength(1));
    expect(service.calls, 1);
    expect(
      controller.state.messages.where((item) => item.role == AiChatRole.user),
      hasLength(1),
    );
  });

  test('没有 terminal event 的 service 进入 invalidResponse 而非永久 loading', () async {
    final controller = XiaowanConversationController(
      service: _EmptyService(),
      attachmentUploader: const UnavailableXiaowanAttachmentUploader(),
      idGenerator: _Ids().next,
      clock: _clock,
    );
    addTearDown(controller.dispose);
    controller.updateDraft(text: '不能永久等待');

    await controller.submit();

    expect(controller.state.phase, XiaowanConversationPhase.failed);
    expect(
      controller.state.failure?.code,
      AiCreativeFailureCode.invalidResponse,
    );
  });

  test('network failures 映射为友好且可重试的产品状态', () {
    const cases = <ApiFailureKind, AiCreativeFailureCode>{
      ApiFailureKind.networkUnavailable:
          AiCreativeFailureCode.networkUnavailable,
      ApiFailureKind.timeout: AiCreativeFailureCode.timeout,
      ApiFailureKind.unauthorized: AiCreativeFailureCode.unauthorized,
      ApiFailureKind.payloadTooLarge: AiCreativeFailureCode.payloadTooLarge,
      ApiFailureKind.unsupportedMedia: AiCreativeFailureCode.unsupportedMedia,
      ApiFailureKind.rateLimited: AiCreativeFailureCode.rateLimited,
      ApiFailureKind.backendUnavailable:
          AiCreativeFailureCode.backendUnavailable,
      ApiFailureKind.serverError: AiCreativeFailureCode.serverError,
    };

    for (final entry in cases.entries) {
      final failure = XiaowanFailurePresentation.fromApiException(
        ApiException(
          kind: entry.key,
          code: 'SAFE_CODE',
          requestId: 'request-safe',
          retryable: true,
        ),
      );
      expect(failure.code, entry.value);
      expect(failure.message, isNotEmpty);
      expect(failure.message, isNot(contains('SAFE_CODE')));
      expect(failure.retryable, isTrue);
    }
  });
}

const _uploadedImage = AiAttachmentReference(
  mediaId: 'media-server-1',
  mediaType: AiAttachmentMediaType.image,
);

AiCreativeRequest _request({
  String message = '',
  List<AiAttachmentReference> attachments = const [],
}) {
  return AiCreativeRequest(
    requestId: 'request-1',
    conversationId: 'conversation-1',
    userMessageId: 'message-1',
    userMessage: message,
    mode: AiCreativeMode.chat,
    attachments: attachments,
  );
}

XiaowanAttachmentDraft _draft() {
  return XiaowanAttachmentDraft(
    bytes: Uint8List.fromList([1, 2, 3]),
    originalFileName: 'draft.png',
    mediaType: XiaowanAttachmentMediaType.image,
    mimeType: 'image/png',
    width: 1,
    height: 1,
    fileSizeBytes: 3,
    source: XiaowanAttachmentSource.photoLibrary,
  );
}

DateTime _clock() => DateTime.utc(2026, 9, 1, 8);

class _Ids {
  var _value = 0;

  String next() => 'generated-${++_value}';
}

class _CompletingService implements AiCreativeService {
  int calls = 0;
  final List<AiCreativeRequest> requests = [];

  @override
  AiServiceAvailability get availability => AiServiceAvailability.configured;

  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) async* {
    calls += 1;
    requests.add(request);
    yield AiChatStarted(conversationId: request.conversationId);
    yield const AiChatTextDelta(text: '这是服务返回');
    yield AiChatCompleted(
      response: AiCreativeResponse(
        conversationId: request.conversationId,
        messageId: 'assistant-1',
        assistantText: '这是服务返回的内容',
        createdAt: _clock(),
      ),
    );
  }
}

class _FailThenCompleteService extends _CompletingService {
  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) async* {
    calls += 1;
    requests.add(request);
    if (calls == 1) {
      yield const AiChatFailed(
        code: AiCreativeFailureCode.networkUnavailable,
        message: '网络不太顺，请稍后再试。',
        retryable: true,
      );
      return;
    }
    yield AiChatCompleted(
      response: AiCreativeResponse(
        conversationId: request.conversationId,
        messageId: 'assistant-2',
        assistantText: '重试后的服务内容',
        createdAt: _clock(),
      ),
    );
  }
}

class _RecordingUploader implements XiaowanAttachmentUploader {
  int calls = 0;

  @override
  XiaowanAttachmentUploadAvailability get availability =>
      XiaowanAttachmentUploadAvailability.configured;

  @override
  Future<AiAttachmentReference> upload(
    XiaowanAttachmentDraft draft, {
    required String requestId,
  }) async {
    calls += 1;
    return _uploadedImage;
  }
}

class _FailUploadOnceUploader implements XiaowanAttachmentUploader {
  final List<String> requestIds = [];

  @override
  XiaowanAttachmentUploadAvailability get availability =>
      XiaowanAttachmentUploadAvailability.configured;

  @override
  Future<AiAttachmentReference> upload(
    XiaowanAttachmentDraft draft, {
    required String requestId,
  }) async {
    requestIds.add(requestId);
    if (requestIds.length == 1) {
      throw ApiException(
        kind: ApiFailureKind.networkUnavailable,
        code: 'UPLOAD_INTERRUPTED',
        requestId: requestId,
        retryable: true,
      );
    }
    return _uploadedImage;
  }
}

class _EmptyService implements AiCreativeService {
  @override
  AiServiceAvailability get availability => AiServiceAvailability.configured;

  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) =>
      const Stream.empty();
}
