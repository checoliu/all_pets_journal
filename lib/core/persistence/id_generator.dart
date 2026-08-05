import 'dart:math';

const _randomUint32UpperBound = 0x100000000;

class IdGenerator {
  IdGenerator({Random? random, DateTime Function()? clock})
    : _random = random ?? Random.secure(),
      _clock = clock ?? DateTime.now;

  final Random _random;
  final DateTime Function() _clock;

  String next(String prefix) {
    final timestamp = _clock().toUtc().microsecondsSinceEpoch;
    final high = _random
        .nextInt(_randomUint32UpperBound)
        .toRadixString(36)
        .padLeft(7, '0');
    final low = _random
        .nextInt(_randomUint32UpperBound)
        .toRadixString(36)
        .padLeft(7, '0');
    return '$prefix-$timestamp-$high$low';
  }
}
