import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

void main() {
  test('converts to global index', () {
    expect(AyahRef(1, 1).index, 1);
    expect(AyahRef(1, 7).index, 7);
    expect(AyahRef(2, 1).index, 8);
    expect(AyahRef(2, 286).index, 293);
    expect(AyahRef(3, 1).index, 294);
    expect(AyahRef(114, 6).index, 6236);
  });

  test('converts from global index', () {
    expect(AyahRef.fromIndex(1), AyahRef(1, 1));
    expect(AyahRef.fromIndex(8), AyahRef(2, 1));
    expect(AyahRef.fromIndex(6236), AyahRef(114, 6));
  });

  test('round-trips every ayah', () {
    for (var i = 1; i <= Quran.ayahCount; i++) {
      expect(AyahRef.fromIndex(i).index, i);
    }
  });

  test('rejects invalid references', () {
    expect(() => AyahRef(0, 1), throwsRangeError);
    expect(() => AyahRef(1, 8), throwsRangeError);
    expect(() => AyahRef(115, 1), throwsRangeError);
    expect(() => AyahRef.fromIndex(0), throwsRangeError);
    expect(() => AyahRef.fromIndex(6237), throwsRangeError);
  });

  test('compares and prints', () {
    expect(AyahRef(2, 1).compareTo(AyahRef(1, 7)), greaterThan(0));
    expect(AyahRef(67, 13).toString(), '67:13');
  });
}
