import 'ayah_range.dart';
import 'madani_data.g.dart';

/// Layout-independent facts about the Quran: surahs and ayah counts
/// (Kufan count).
abstract final class Quran {
  /// Number of surahs.
  static const int surahCount = 114;

  /// Number of ayahs. Ayahs are addressed by a global index `1..ayahCount`
  /// in mushaf order.
  static const int ayahCount = 6236;

  /// The whole Quran as one range.
  static const AyahRange all = AyahRange(1, ayahCount);

  static final List<int> _surahStarts = () {
    final starts = <int>[];
    var next = 1;
    for (final count in madaniSurahAyahCounts) {
      starts.add(next);
      next += count;
    }
    return List<int>.unmodifiable(starts);
  }();

  /// Information about surah number [surah] (1..114).
  static Surah surah(int surah) {
    RangeError.checkValueInInterval(surah, 1, surahCount, 'surah');
    return Surah._(surah);
  }

  /// All 114 surahs in order.
  static List<Surah> get surahs => [
    for (var i = 1; i <= surahCount; i++) Surah._(i),
  ];

  /// Number of the surah containing the ayah with global [index].
  static int surahOf(int index) {
    checkIndex(index);
    var lo = 0;
    var hi = surahCount - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_surahStarts[mid] <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  /// Global index of the first ayah of [surah].
  static int surahStart(int surah) => _surahStarts[surah - 1];

  /// Ayah starts of all surahs, ascending.
  static List<int> get surahStarts => _surahStarts;

  /// Throws a [RangeError] unless [index] is a valid global ayah index.
  static void checkIndex(int index) =>
      RangeError.checkValueInInterval(index, 1, ayahCount, 'index');
}

/// A surah with its names and ayah range.
final class Surah {
  const Surah._(this.number);

  /// Surah number, 1..114.
  final int number;

  /// Number of ayahs in the surah.
  int get ayahCount => madaniSurahAyahCounts[number - 1];

  /// Arabic name (with diacritics, as written after "سورة").
  String get nameAr => madaniSurahNamesAr[number - 1];

  /// Transliterated name.
  String get nameEn => madaniSurahNamesEn[number - 1];

  /// Whether the surah is Makki (otherwise Madani).
  bool get isMakki => madaniSurahIsMakki[number - 1];

  /// Global ayah range of the surah.
  AyahRange get range {
    final start = Quran.surahStart(number);
    return AyahRange(start, start + ayahCount - 1);
  }

  @override
  bool operator ==(Object other) => other is Surah && other.number == number;

  @override
  int get hashCode => number.hashCode;

  @override
  String toString() => 'Surah($number)';
}
