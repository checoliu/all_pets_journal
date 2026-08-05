import 'dart:math';

import 'package:all_pets_journal/core/persistence/id_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('集中式 ID 生成器在 Dart Web 使用有效的 32 位随机上限', () {
    final generator = IdGenerator(
      random: Random(7),
      clock: () => DateTime.utc(2026, 7, 27, 12),
    );

    final ids = {
      for (var index = 0; index < 100; index++) generator.next('pet'),
    };

    expect(ids, hasLength(100));
    expect(ids.every((id) => id.startsWith('pet-')), isTrue);
  });
}
