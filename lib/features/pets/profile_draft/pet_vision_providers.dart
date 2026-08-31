import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pet_vision_client.dart';

final petVisionClientProvider = Provider<PetVisionClient>(
  (ref) => const UnavailablePetVisionClient(),
);
