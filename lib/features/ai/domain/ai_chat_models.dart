enum AiChatRole { user, assistant }

enum AiCreativeMode { chat, videoIdea, shootingScript, caption, narration }

enum AiAttachmentMediaType { image }

class AiAttachmentReference {
  const AiAttachmentReference({required this.mediaId, required this.mediaType});

  /// Opaque media identity returned by the WanChong backend after an explicit
  /// upload. This is deliberately not a local path or provider URL.
  final String mediaId;
  final AiAttachmentMediaType mediaType;
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.attachments = const [],
  });

  final String id;
  final AiChatRole role;
  final String content;
  final DateTime createdAt;
  final List<AiAttachmentReference> attachments;
}

class AiConversation {
  const AiConversation({
    required this.id,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
    this.petId,
  });

  final String id;
  final String? petId;
  final List<AiChatMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class AiCreativeRequest {
  const AiCreativeRequest({
    required this.requestId,
    required this.conversationId,
    required this.userMessageId,
    required this.userMessage,
    required this.mode,
    this.petId,
    this.selectedRecordIds = const [],
    this.attachments = const [],
  });

  final String requestId;
  final String conversationId;
  final String userMessageId;
  final String? petId;
  final String userMessage;
  final AiCreativeMode mode;
  final List<String> selectedRecordIds;
  final List<AiAttachmentReference> attachments;

  bool get hasContent =>
      userMessage.trim().isNotEmpty || attachments.isNotEmpty;
}

class AiCreativeResponse {
  const AiCreativeResponse({
    required this.conversationId,
    required this.messageId,
    required this.assistantText,
    required this.createdAt,
  });

  final String conversationId;
  final String messageId;
  final String assistantText;
  final DateTime createdAt;
}

enum AiCreativeFailureCode {
  serviceNotConfigured,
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

sealed class AiChatEvent {
  const AiChatEvent();
}

final class AiChatStarted extends AiChatEvent {
  const AiChatStarted({required this.conversationId});

  final String conversationId;
}

final class AiChatTextDelta extends AiChatEvent {
  const AiChatTextDelta({required this.text});

  final String text;
}

final class AiChatCompleted extends AiChatEvent {
  const AiChatCompleted({required this.response});

  final AiCreativeResponse response;
}

final class AiChatFailed extends AiChatEvent {
  const AiChatFailed({
    required this.code,
    required this.message,
    this.retryable = false,
    this.retryAfter,
  });

  final AiCreativeFailureCode code;
  final String message;
  final bool retryable;
  final Duration? retryAfter;
}
