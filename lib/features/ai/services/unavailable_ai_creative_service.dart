import '../domain/ai_chat_models.dart';
import 'ai_creative_service.dart';

class UnavailableAiCreativeService implements AiCreativeService {
  const UnavailableAiCreativeService();

  @override
  AiServiceAvailability get availability => AiServiceAvailability.unavailable;

  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) async* {
    yield const AiChatFailed(
      code: AiCreativeFailureCode.serviceNotConfigured,
      message: '小万还在准备中。',
    );
  }
}
