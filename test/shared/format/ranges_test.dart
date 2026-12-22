import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/l10n/app_localizations_ar.dart';
import 'package:rasikh/l10n/app_localizations_en.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh/shared/format/ranges.dart';
import 'package:rasikh_core/rasikh_core.dart';

AyahRange span(int s1, int a1, int s2, int a2) =>
    AyahRange(AyahRef(s1, a1).index, AyahRef(s2, a2).index);

void main() {
  final ar = RangeFormatter(AppLocalizationsAr(), DigitStyle.arabicIndic);
  final en = RangeFormatter(AppLocalizationsEn(), DigitStyle.western);

  group('surahName', () {
    test('drops diacritics and keeps the madda', () {
      expect(arabicSurahName(67), 'الملك');
      expect(arabicSurahName(3), 'آل عمران');
      expect(arabicSurahName(5), 'المائدة');
      expect(arabicSurahName(34), 'سبأ');
      expect(arabicSurahName(55), 'الرحمن');
    });

    test('follows the UI language', () {
      expect(AppLocalizationsAr().surahName(2), 'البقرة');
      expect(AppLocalizationsEn().surahName(2), 'Al-Baqarah');
      expect(AppLocalizationsEn().surahName(1), 'Al-Fātihah');
    });
  });

  group('range', () {
    test('inside one surah', () {
      expect(ar.range(span(67, 13, 67, 22)), 'الملك ١٣–٢٢');
      expect(en.range(span(67, 13, 67, 22)), 'Al-Mulk 13–22');
    });

    test('whole surah and single ayah', () {
      expect(ar.range(Quran.surah(31).range), 'لقمان');
      expect(ar.range(AyahRange.single(AyahRef(2, 255).index)), 'البقرة ٢٥٥');
    });

    test('across surahs', () {
      expect(ar.range(span(66, 1, 67, 12)), 'التحريم ١ – الملك ١٢');
      expect(ar.range(span(66, 1, 67, 30)), 'التحريم – الملك');
      expect(en.range(span(66, 1, 67, 12)), 'At-Taḥrīm 1 – Al-Mulk 12');
    });
  });

  test('several ranges are joined and summed up', () {
    final set = RangeSet([
      span(2, 1, 2, 5),
      Quran.surah(67).range,
      Quran.surah(78).range,
      Quran.surah(80).range,
      Quran.surah(82).range,
    ]);
    expect(ar.ranges(set), 'البقرة ١–٥، الملك، و٣ مقاطع أخرى');
    expect(en.ranges(set), 'Al-Baqarah 1–5, Al-Mulk, and 3 more ranges');
    expect(
      ar.ranges(RangeSet([span(2, 1, 2, 5), Quran.surah(67).range])),
      'البقرة ١–٥، الملك',
    );
  });

  test('page notes', () {
    expect(ar.pages(RangeSet.single(span(67, 13, 67, 22))), 'ص ٥٦٣');
    expect(ar.pages(RangeSet.single(span(66, 1, 67, 12))), 'ص ٥٦٠–٥٦٢');
    expect(en.pages(RangeSet.single(span(66, 1, 67, 12))), 'pp. 560–562');
    expect(en.pages(RangeSet.single(span(67, 13, 67, 22))), 'p. 563');
  });

  test('amounts', () {
    expect(ar.ayahCount(10), '١٠ آيات');
    expect(ar.ayahCount(1), 'آية واحدة');
    expect(ar.ayahCount(15), '١٥ آية');
    expect(en.ayahCount(10), '10 ayahs');
    expect(ar.pageCount(4.1), '٤ صفحات');
    expect(ar.pageCount(1.4), '١٫٥ صفحة');
    expect(en.pageCount(1), '1 page');
    expect(en.pageCount(0.2), '0.5 pages');
  });
}
