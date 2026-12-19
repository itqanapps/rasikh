import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/shared/format/surah_search.dart';

void main() {
  List<int> find(String q) => [
    for (var n = 1; n <= 114; n++)
      if (surahMatches(q, n)) n,
  ];

  test('finds surahs by number in either digit style', () {
    expect(find('67'), [67]);
    expect(find('٦٧'), [67]);
  });

  test('ignores diacritics and letter variants', () {
    expect(find('البقرة'), [2]);
    expect(find('بقره'), [2]);
    expect(find('الْمُلْك'), [67]);
    expect(find('الاعلى'), [87]);
    expect(find('سورة يس'), [36]);
  });

  test('finds surahs by English name', () {
    expect(find('baqara'), [2]);
    expect(find('Mulk'), [67]);
  });

  test('an empty query matches everything', () {
    expect(find('  '), hasLength(114));
  });
}
