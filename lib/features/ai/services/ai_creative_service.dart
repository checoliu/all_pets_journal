import '../domain/ai_chat_models.dart';

abstract interface class AiCreativeService {
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request);
}
