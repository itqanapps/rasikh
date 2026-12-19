import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

int idx(int surah, int ayah) => AyahRef(surah, ayah).index;

void main() {
  const layout = madaniLayout;

  group('Quran structure', () {
    test('has 114 surahs and 6236 ayahs', () {
      expect(Quran.surahs, hasLength(114));
      expect(Quran.surahs.fold(0, (sum, s) => sum + s.ayahCount), 6236);
      expect(Quran.surah(114).range.end, Quran.ayahCount);
    });

    test('surah facts', () {
      final fatiha = Quran.surah(1);
      expect(fatiha.ayahCount, 7);
      expect(fatiha.range, const AyahRange(1, 7));
      expect(fatiha.isMakki, isTrue);
      expect(fatiha.nameEn, 'Al-Fātihah');
      expect(fatiha.nameAr, contains('الفَاتِحَةِ'));
      expect(Quran.surah(2).ayahCount, 286);
      expect(Quran.surah(2).isMakki, isFalse);
      expect(Quran.surah(67).nameEn, 'Al-Mulk');
      expect(Quran.surah(114).nameEn, 'An-Nās');
      expect(() => Quran.surah(0), throwsRangeError);
      expect(() => Quran.surah(115), throwsRangeError);
    });

    test('surahOf', () {
      expect(Quran.surahOf(1), 1);
      expect(Quran.surahOf(7), 1);
      expect(Quran.surahOf(8), 2);
      expect(Quran.surahOf(6236), 114);
      expect(() => Quran.surahOf(0), throwsRangeError);
      expect(() => Quran.surahOf(6237), throwsRangeError);
    });
  });

  group('layout counts', () {
    test('604 pages, 240 rub, 60 hizb, 30 juz, 114 surahs', () {
      expect(layout.pageCount, 604);
      expect(layout.unitCount(QuranDivision.rub), 240);
      expect(layout.unitCount(QuranDivision.hizb), 60);
      expect(layout.unitCount(QuranDivision.juz), 30);
      expect(layout.unitCount(QuranDivision.surah), 114);
    });

    test('units of every division tile the whole Quran', () {
      for (final division in QuranDivision.values) {
        var next = 1;
        for (var u = 1; u <= layout.unitCount(division); u++) {
          final r = layout.unitRange(division, u);
          expect(r.start, next, reason: '$division $u');
          next = r.end + 1;
        }
        expect(next, Quran.ayahCount + 1);
      }
    });
  });

  group('known boundaries (Madani 604)', () {
    test('page 1 is 1:1-1:7 and page 2 starts at 2:1', () {
      expect(layout.pageRange(1), AyahRange(idx(1, 1), idx(1, 7)));
      expect(layout.pageRange(2).start, idx(2, 1));
      expect(layout.pageRange(2).end, idx(2, 5));
    });

    test('page 604 starts at 112:1 and ends the Quran', () {
      expect(layout.pageRange(604), AyahRange(idx(112, 1), 6236));
    });

    test('al-Mulk 67:1 starts page 562', () {
      expect(layout.pageOf(idx(67, 1)), 562);
      expect(layout.pageRange(562).start, idx(67, 1));
    });

    test('juz starts', () {
      expect(layout.unitRange(QuranDivision.juz, 2).start, idx(2, 142));
      expect(layout.unitRange(QuranDivision.juz, 30).start, idx(78, 1));
      expect(layout.juzOf(idx(78, 1)), 30);
      expect(layout.juzOf(idx(77, 50)), 29);
      expect(layout.pageOf(idx(78, 1)), 582);
    });

    test('hizb and rub starts', () {
      expect(layout.unitRange(QuranDivision.rub, 2).start, idx(2, 26));
      expect(layout.unitRange(QuranDivision.hizb, 2).start, idx(2, 75));
      expect(layout.unitRange(QuranDivision.hizb, 60).start, idx(87, 1));
      expect(layout.unitRange(QuranDivision.rub, 240).start, idx(100, 9));
      expect(layout.hizbOf(idx(2, 74)), 1);
      expect(layout.rubOf(idx(2, 25)), 1);
      expect(layout.rubOf(idx(2, 26)), 2);
    });

    test('isUnitEnd', () {
      expect(layout.isUnitEnd(QuranDivision.surah, 7), isTrue);
      expect(layout.isUnitEnd(QuranDivision.surah, 6), isFalse);
      expect(layout.isUnitEnd(QuranDivision.page, idx(2, 5)), isTrue);
      expect(layout.isUnitEnd(QuranDivision.juz, 6236), isTrue);
    });
  });

  group('page weight', () {
    test('a whole page weighs 1', () {
      expect(layout.rangePageWeight(layout.pageRange(1)), closeTo(1, 1e-9));
      expect(layout.rangePageWeight(layout.pageRange(300)), closeTo(1, 1e-9));
    });

    test('partial pages are fractions of their ayah counts', () {
      // Page 2 has 5 ayahs (2:1-2:5); page 3 has 11 (2:6-2:16).
      expect(
        layout.rangePageWeight(AyahRange(idx(2, 4), idx(2, 8))),
        closeTo(2 / 5 + 3 / 11, 1e-9),
      );
    });

    test('the whole Quran weighs 604 pages', () {
      expect(layout.pageWeight(RangeSet.single(Quran.all)), closeTo(604, 1e-6));
    });

    test('pageWeight sums ranges', () {
      final set = RangeSet([layout.pageRange(1), layout.pageRange(10)]);
      expect(layout.pageWeight(set), closeTo(2, 1e-9));
    });

    test('display rounding', () {
      expect(roundPagesForDisplay(0), 0);
      expect(roundPagesForDisplay(1e-12), 0);
      expect(roundPagesForDisplay(-1e-12), 0);
      expect(roundPagesForDisplay(0.1), 0.5);
      expect(roundPagesForDisplay(1.2), 1);
      expect(roundPagesForDisplay(1.3), 1.5);
      expect(roundPagesForDisplay(3.76), 4);
    });
  });
}
