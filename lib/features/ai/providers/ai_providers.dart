import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ai_creative_service.dart';
import '../services/unavailable_ai_creative_service.dart';

final aiCreativeServiceProvider = Provider<AiCreativeService>(
  (ref) => const UnavailableAiCreativeService(),
);
