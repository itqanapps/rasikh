import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/ids.dart';

void main() {
  test('newId is 32 hex characters and unique', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids, hasLength(1000));
    expect(ids.every(RegExp(r'^[0-9a-f]{32}$').hasMatch), isTrue);
  });
}
