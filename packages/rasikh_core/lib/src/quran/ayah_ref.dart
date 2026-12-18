import 'quran.dart';

/// An ayah addressed as (surah, ayah number within the surah).
final class AyahRef implements Comparable<AyahRef> {
  /// Creates a reference; throws a [RangeError] if it does not exist.
  AyahRef(this.surah, this.ayah) {
    RangeError.checkValueInInterval(surah, 1, Quran.surahCount, 'surah');
    RangeError.checkValueInInterval(
      ayah,
      1,
      Quran.surah(surah).ayahCount,
      'ayah',
    );
  }

  /// The reference of the ayah with global [index] (1..6236).
  factory AyahRef.fromIndex(int index) {
    final surah = Quran.surahOf(index);
    return AyahRef(surah, index - Quran.surahStart(surah) + 1);
  }

  /// Surah number, 1..114.
  final int surah;

  /// Ayah number within the surah, starting at 1.
  final int ayah;

  /// Global index of this ayah, 1..6236 in mushaf order.
  int get index => Quran.surahStart(surah) + ayah - 1;

  @override
  int compareTo(AyahRef other) => index.compareTo(other.index);

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => '$surah:$ayah';
}
