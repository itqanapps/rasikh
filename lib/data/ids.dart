import 'dart:math';

final _random = Random.secure();

/// A new random identifier for events and plans (128 bits, hex).
String newId() => [
  for (var i = 0; i < 16; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
