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

  test('ignores Latin diacritics, apostrophes, hyphens and the article', () {
    for (final q in [
      'baqara',
      'baqarah',
      'al baqarah',
      'Al-Baqarah',
      'albaqara',
      'al-baqara',
      'AL BAQARAH',
    ]) {
      expect(find(q), [2], reason: q);
    }
    expect(find('fatiha'), [1]);
    expect(find('Al-Fātiḥah'), [1]);
    expect(find('al fatihah'), [1]);
    expect(find('maida'), [5]);
    expect(find("al-ma'idah"), [5]);
    expect(find('Al-Māʾidah'), [5]);
    expect(find('anam'), [6]);
    expect(find("al-an'am"), [6]);
    expect(find('ash shams'), [91]);
    expect(find('al shams'), [91]);
    expect(find('ikhlas'), [112]);
    expect(find('nas'), contains(114));
    expect(find('ya sin'), [36]);
    expect(find('yasin'), [36]);
    expect(find('surah mulk'), [67]);
  });

  test('Latin forms drop marks and the article', () {
    expect(latinSearchForms('Al-Fātihah'), ['alfatihah', 'fatihah']);
    expect(latinSearchForms('Aṣ-Ṣaff'), ['assaff', 'saff']);
    expect(latinSearchForms('Yā-Sīn'), ['yasin']);
  });

  test('an empty query matches everything', () {
    expect(find('  '), hasLength(114));
  });
}
