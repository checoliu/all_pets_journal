import 'dart:math';

import 'database_constants.dart';
import 'repositories/app_metadata_repository.dart';

class LocalActorIdentityService {
  LocalActorIdentityService(this._metadata, {Random? random})
    : _random = random ?? Random.secure();

  final AppMetadataRepository _metadata;
  final Random _random;

  Future<String> getOrCreate() async {
    final existing = await _metadata.getValue(metadataLocalActorId);
    if (existing != null && _uuidV4Pattern.hasMatch(existing)) {
      return existing;
    }
    final value = _uuidV4();
    await _metadata.setValue(metadataLocalActorId, value);
    return value;
  }

  String _uuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int value) => value.toRadixString(16).padLeft(2, '0');
    final text = bytes.map(hex).join();
    return '${text.substring(0, 8)}-${text.substring(8, 12)}-'
        '${text.substring(12, 16)}-${text.substring(16, 20)}-'
        '${text.substring(20)}';
  }
}

final _uuidV4Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);
