import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../domain/ai_chat_models.dart';
import '../domain/xiaowan_attachment_draft.dart';
import '../services/ai_creative_service.dart';
import '../services/xiaowan_attachment_uploader.dart';

enum XiaowanConversationPhase {
  idle,
  draftReady,
  submitting,
  streaming,
  completed,
  failed,
  unavailable,
}

class XiaowanConversationState {
  const XiaowanConversationState({
    required this.phase,
    this.messages = const [],
    this.draftText = '',
    this.draftAttachments = const [],
    this.failure,
    this.streamingText = '',
  });

  final XiaowanConversationPhase phase;
  final List<AiChatMessage> messages;
  final String draftText;
  final List<XiaowanAttachmentDraft> draftAttachments;
  XiaowanAttachmentDraft? get draftAttachment =>
      draftAttachments.isEmpty ? null : draftAttachments.first;
  final AiChatFailed? failure;
  final String streamingText;
}

class XiaowanFailurePresentation {
  const XiaowanFailurePresentation({
    required this.code,
    required this.message,
    required this.retryable,
    this.retryAfter,
  });

  final AiCreativeFailureCode code;
  final String message;
  final bool retryable;
  final Duration? retryAfter;

  factory XiaowanFailurePresentation.fromApiException(ApiException error) {
    final (code, message) = switch (error.kind) {
      ApiFailureKind.configurationUnavailable => (
        AiCreativeFailureCode.serviceNotConfigured,
        '小万还在准备中。',
      ),
      ApiFailureKind.networkUnavailable => (
        AiCreativeFailureCode.networkUnavailable,
        '网络不太顺，请稍后再试。',
      ),
      ApiFailureKind.timeout => (AiCreativeFailureCode.timeout, '等待超时，请再试一次。'),
      ApiFailureKind.unauthorized => (
        AiCreativeFailureCode.unauthorized,
        '登录状态已失效，请重新登录后再试。',
      ),
      ApiFailureKind.payloadTooLarge => (
        AiCreativeFailureCode.payloadTooLarge,
        '照片太大，请换一张再试。',
      ),
      ApiFailureKind.unsupportedMedia => (
        AiCreativeFailureCode.unsupportedMedia,
        '暂不支持这类文件，请选择常见图片格式。',
      ),
      ApiFailureKind.rateLimited => (
        AiCreativeFailureCode.rateLimited,
        '小万有点忙，请稍后再试。',
      ),
      ApiFailureKind.backendUnavailable => (
        AiCreativeFailureCode.backendUnavailable,
        '小万暂时无法回应，请稍后再试。',
      ),
      ApiFailureKind.serverError => (
        AiCreativeFailureCode.serverError,
        '小万暂时无法回应，请稍后再试。',
      ),
      ApiFailureKind.invalidResponse => (
        AiCreativeFailureCode.invalidResponse,
        '这次回复没有准备好，请再试一次。',
      ),
      ApiFailureKind.unknown => (
        AiCreativeFailureCode.unknown,
        '暂时没能完成，请稍后再试。',
      ),
    };
    return XiaowanFailurePresentation(
      code: code,
      message: message,
      retryable: error.retryable,
      retryAfter: error.retryAfter,
    );
  }

  AiChatFailed toEvent() => AiChatFailed(
    code: code,
    message: message,
    retryable: retryable,
    retryAfter: retryAfter,
  );
}

class XiaowanConversationController extends ChangeNotifier {
  factory XiaowanConversationController({
    required AiCreativeService service,
    required XiaowanAttachmentUploader attachmentUploader,
    required String Function() idGenerator,
    DateTime Function()? clock,
  }) {
    return XiaowanConversationController._(
      service,
      attachmentUploader,
      idGenerator,
      clock ?? DateTime.now,
      idGenerator(),
      XiaowanConversationState(
        phase: service.availability == AiServiceAvailability.configured
            ? XiaowanConversationPhase.idle
            : XiaowanConversationPhase.unavailable,
      ),
    );
  }

  XiaowanConversationController._(
    this._service,
    this._attachmentUploader,
    this._idGenerator,
    this._clock,
    this._conversationId,
    this._state,
  );

  static const _unchangedAttachment = Object();

  final AiCreativeService _service;
  final XiaowanAttachmentUploader _attachmentUploader;
  final String Function() _idGenerator;
  final DateTime Function() _clock;
  final String _conversationId;

  XiaowanConversationState _state;
  AiCreativeRequest? _lastRequest;
  String? _lastAttemptRequestId;
  bool _isDisposed = false;

  XiaowanConversationState get state => _state;

  bool get canSubmit {
    if (_service.availability != AiServiceAvailability.configured ||
        _state.phase == XiaowanConversationPhase.submitting ||
        _state.phase == XiaowanConversationPhase.streaming) {
      return false;
    }
    final hasContent =
        _state.draftText.trim().isNotEmpty ||
        _state.draftAttachments.isNotEmpty;
    if (!hasContent) return false;
    return _state.draftAttachments.isEmpty ||
        _attachmentUploader.availability ==
            XiaowanAttachmentUploadAvailability.configured;
  }

  void updateDraft({
    String? text,
    List<XiaowanAttachmentDraft>? attachments,
    Object? attachment = _unchangedAttachment,
  }) {
    assert(
      attachments == null || identical(attachment, _unchangedAttachment),
      'Use attachments or the legacy attachment parameter, not both.',
    );
    final nextAttachments = attachments != null
        ? List<XiaowanAttachmentDraft>.unmodifiable(attachments)
        : identical(attachment, _unchangedAttachment)
        ? _state.draftAttachments
        : attachment == null
        ? const <XiaowanAttachmentDraft>[]
        : <XiaowanAttachmentDraft>[attachment as XiaowanAttachmentDraft];
    final nextText = text ?? _state.draftText;
    _setState(
      XiaowanConversationState(
        phase: _service.availability == AiServiceAvailability.unavailable
            ? XiaowanConversationPhase.unavailable
            : (nextText.trim().isNotEmpty || nextAttachments.isNotEmpty)
            ? XiaowanConversationPhase.draftReady
            : XiaowanConversationPhase.idle,
        messages: _state.messages,
        draftText: nextText,
        draftAttachments: nextAttachments,
      ),
    );
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    final requestId = _idGenerator();
    _lastRequest = null;
    _lastAttemptRequestId = requestId;
    await _submitDraft(requestId);
  }

  Future<void> _submitDraft(String requestId) async {
    _setPhase(XiaowanConversationPhase.submitting);

    try {
      final attachments = <AiAttachmentReference>[];
      for (final draftAttachment in _state.draftAttachments) {
        attachments.add(
          await _attachmentUploader.upload(
            draftAttachment,
            requestId: requestId,
          ),
        );
      }

      final request = AiCreativeRequest(
        requestId: requestId,
        conversationId: _conversationId,
        userMessageId: _idGenerator(),
        userMessage: _state.draftText.trim(),
        mode: AiCreativeMode.chat,
        attachments: attachments,
      );
      _lastRequest = request;
      final userMessage = AiChatMessage(
        id: request.userMessageId,
        role: AiChatRole.user,
        content: request.userMessage.isEmpty
            ? '发送了 ${request.attachments.length} 张照片'
            : request.userMessage,
        createdAt: _clock(),
        attachments: request.attachments,
      );
      _setState(
        XiaowanConversationState(
          phase: XiaowanConversationPhase.submitting,
          messages: [..._state.messages, userMessage],
        ),
      );
      await _consume(request);
    } on ApiException catch (error) {
      _setFailure(XiaowanFailurePresentation.fromApiException(error).toEvent());
    } on Object {
      _setFailure(
        const AiChatFailed(
          code: AiCreativeFailureCode.unknown,
          message: '暂时没能完成，请稍后再试。',
          retryable: true,
        ),
      );
    }
  }

  Future<void> retry() async {
    if (_state.phase != XiaowanConversationPhase.failed ||
        _state.failure?.retryable != true) {
      return;
    }
    final request = _lastRequest;
    if (request == null) {
      final requestId = _lastAttemptRequestId;
      if (requestId != null && canSubmit) {
        await _submitDraft(requestId);
      }
      return;
    }
    _setPhase(XiaowanConversationPhase.submitting);
    await _consume(request);
  }

  Future<void> _consume(AiCreativeRequest request) async {
    try {
      await for (final event in _service.sendMessage(request)) {
        switch (event) {
          case AiChatStarted():
            _setPhase(XiaowanConversationPhase.streaming);
          case AiChatTextDelta():
            _setState(
              XiaowanConversationState(
                phase: XiaowanConversationPhase.streaming,
                messages: _state.messages,
                streamingText: '${_state.streamingText}${event.text}',
              ),
            );
          case AiChatCompleted():
            _setState(
              XiaowanConversationState(
                phase: XiaowanConversationPhase.completed,
                messages: [
                  ..._state.messages,
                  AiChatMessage(
                    id: event.response.messageId,
                    role: AiChatRole.assistant,
                    content: event.response.assistantText,
                    createdAt: event.response.createdAt,
                  ),
                ],
              ),
            );
          case AiChatFailed():
            _setFailure(event);
        }
      }
      if (_state.phase == XiaowanConversationPhase.submitting ||
          _state.phase == XiaowanConversationPhase.streaming) {
        _setFailure(
          const AiChatFailed(
            code: AiCreativeFailureCode.invalidResponse,
            message: '这次回复没有准备好，请再试一次。',
            retryable: true,
          ),
        );
      }
    } on ApiException catch (error) {
      _setFailure(XiaowanFailurePresentation.fromApiException(error).toEvent());
    } on Object {
      _setFailure(
        const AiChatFailed(
          code: AiCreativeFailureCode.unknown,
          message: '暂时没能完成，请稍后再试。',
          retryable: true,
        ),
      );
    }
  }

  void _setPhase(XiaowanConversationPhase phase) {
    _setState(
      XiaowanConversationState(
        phase: phase,
        messages: _state.messages,
        draftText: _state.draftText,
        draftAttachments: _state.draftAttachments,
        failure: _state.failure,
        streamingText: _state.streamingText,
      ),
    );
  }

  void _setFailure(AiChatFailed failure) {
    _setState(
      XiaowanConversationState(
        phase: XiaowanConversationPhase.failed,
        messages: _state.messages,
        draftText: _state.draftText,
        draftAttachments: _state.draftAttachments,
        failure: failure,
        streamingText: _state.streamingText,
      ),
    );
  }

  void _setState(XiaowanConversationState value) {
    if (_isDisposed) return;
    _state = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
