import '../domain/ai_chat_models.dart';

enum AiServiceAvailability { unavailable, configured }

abstract interface class AiCreativeService {
  AiServiceAvailability get availability;

  Stream<AiChatEvent> sendMessage(AiCreativeRequest request);
}
