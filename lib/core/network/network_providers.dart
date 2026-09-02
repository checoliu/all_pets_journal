import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'wan_chong_backend_client.dart';

/// Injection point for the unified WanChong backend.
///
/// The current App intentionally registers an unavailable adapter until the
/// reviewed API base configuration and transport implementation exist.
final wanChongBackendClientProvider = Provider<WanChongBackendClient>(
  (ref) => const UnavailableWanChongBackendClient(),
);
