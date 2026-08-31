enum AiChatRole { user, assistant }

enum AiCreativeMode { chat, videoIdea, shootingScript, caption, narration }

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final AiChatRole role;
  final String content;
  final DateTime createdAt;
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
    required this.conversationId,
    required this.userMessage,
    required this.mode,
    this.petId,
    this.selectedRecordIds = const [],
  });

  final String conversationId;
  final String? petId;
  final String userMessage;
  final AiCreativeMode mode;
  final List<String> selectedRecordIds;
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

enum AiCreativeFailureCode { serviceNotConfigured }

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
  const AiChatFailed({required this.code, required this.message});

  final AiCreativeFailureCode code;
  final String message;
}
