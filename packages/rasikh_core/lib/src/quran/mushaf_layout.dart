import 'ayah_range.dart';
import 'quran.dart';
import 'range_set.dart';

/// Ways of dividing the Quran into consecutive units.
enum QuranDivision {
  /// 114 surahs.
  surah,

  /// 30 ajza'.
  juz,

  /// 60 ahzab (4 rub' each).
  hizb,

  /// 240 arba' (quarters of a hizb).
  rub,

  /// Mushaf pages (layout dependent).
  page,
}

/// A printed mushaf layout: where pages and divisions start.
///
/// Implementations only supply the unit starts; lookups are derived.
abstract class MushafLayout {
  /// Const constructor for subclasses.
  const MushafLayout();

  /// Stable identifier, e.g. `madani604`.
  String get id;

  /// Ascending global indices of the first ayah of every unit of [division].
  List<int> unitStarts(QuranDivision division);

  /// Number of units of [division].
  int unitCount(QuranDivision division) => unitStarts(division).length;

  /// Number (1-based) of the unit of [division] containing ayah [index].
  int unitOf(QuranDivision division, int index) {
    Quran.checkIndex(index);
    final starts = unitStarts(division);
    var lo = 0;
    var hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  /// Ayah range of unit number [unit] (1-based) of [division].
  AyahRange unitRange(QuranDivision division, int unit) {
    final starts = unitStarts(division);
    RangeError.checkValueInInterval(unit, 1, starts.length, 'unit');
    final end = unit < starts.length ? starts[unit] - 1 : Quran.ayahCount;
    return AyahRange(starts[unit - 1], end);
  }

  /// Whether ayah [index] is the last ayah of its unit of [division].
  bool isUnitEnd(QuranDivision division, int index) =>
      index == Quran.ayahCount ||
      unitOf(division, index) != unitOf(division, index + 1);

  /// Number of pages.
  int get pageCount => unitCount(QuranDivision.page);

  /// Page containing ayah [index].
  int pageOf(int index) => unitOf(QuranDivision.page, index);

  /// Ayah range of [page].
  AyahRange pageRange(int page) => unitRange(QuranDivision.page, page);

  /// Juz containing ayah [index].
  int juzOf(int index) => unitOf(QuranDivision.juz, index);

  /// Hizb containing ayah [index].
  int hizbOf(int index) => unitOf(QuranDivision.hizb, index);

  /// Rub' containing ayah [index].
  int rubOf(int index) => unitOf(QuranDivision.rub, index);

  /// Surah containing ayah [index].
  int surahOf(int index) => unitOf(QuranDivision.surah, index);

  /// Share of a page that ayah [index] stands for: `1 / ayahs on its page`.
  double ayahWeight(int index) => 1 / pageRange(pageOf(index)).length;

  /// Page weight of [range]: for every page it touches, the fraction of the
  /// page's ayahs that it covers, summed.
  double rangePageWeight(AyahRange range) {
    var total = 0.0;
    for (var p = pageOf(range.start); p <= pageOf(range.end); p++) {
      final page = pageRange(p);
      total += page.intersect(range)!.length / page.length;
    }
    return total;
  }

  /// Page weight of all ranges in [set].
  double pageWeight(RangeSet set) =>
      set.ranges.fold(0.0, (sum, r) => sum + rangePageWeight(r));
}

/// Rounds a page amount for display: to the nearest half page, at least
/// half a page for any non-zero amount. Amounts below 1e-6 (floating-point
/// leftovers of summed ayah weights) count as zero.
double roundPagesForDisplay(double pages) {
  if (pages < 1e-6) return 0;
  final rounded = (pages * 2).round() / 2;
  return rounded < 0.5 ? 0.5 : rounded;
}
