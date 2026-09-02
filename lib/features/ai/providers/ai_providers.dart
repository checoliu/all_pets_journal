import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ai_creative_service.dart';
import '../services/unavailable_ai_creative_service.dart';
import '../services/xiaowan_attachment_uploader.dart';

final aiCreativeServiceProvider = Provider<AiCreativeService>(
  (ref) => const UnavailableAiCreativeService(),
);

final xiaowanAttachmentUploaderProvider = Provider<XiaowanAttachmentUploader>(
  (ref) => const UnavailableXiaowanAttachmentUploader(),
);
