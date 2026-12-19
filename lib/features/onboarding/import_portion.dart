import 'package:rasikh_core/rasikh_core.dart';

/// How a portion was picked in setup.
enum PortionKind { juz, surah, range }

/// A piece of the Quran marked as memorized in setup: a juz, a surah or a
/// custom range. Each portion gets its own strength.
final class ImportPortion {
  const ImportPortion.juz(int this.number)
    : kind = PortionKind.juz,
      custom = null;

  const ImportPortion.surah(int this.number)
    : kind = PortionKind.surah,
      custom = null;

  const ImportPortion.range(AyahRange this.custom)
    : kind = PortionKind.range,
      number = null;

  final PortionKind kind;

  /// Juz or surah number.
  final int? number;

  /// The range of a custom portion.
  final AyahRange? custom;

  /// The ayahs it covers.
  AyahRange get range => switch (kind) {
    PortionKind.juz => madaniLayout.unitRange(QuranDivision.juz, number!),
    PortionKind.surah => Quran.surah(number!).range,
    PortionKind.range => custom!,
  };

  @override
  bool operator ==(Object other) =>
      other is ImportPortion &&
      other.kind == kind &&
      other.number == number &&
      other.custom == custom;

  @override
  int get hashCode => Object.hash(kind, number, custom);

  @override
  String toString() => 'ImportPortion(${kind.name} ${number ?? custom})';
}

/// The surah a juz starts in.
int juzFirstSurah(int juz) =>
    Quran.surahOf(madaniLayout.unitRange(QuranDivision.juz, juz).start);

/// The juz a surah starts in.
int surahJuz(int surah) =>
    madaniLayout.unitOf(QuranDivision.juz, Quran.surahStart(surah));

/// One `Imported` range per piece of [portions], in mushaf order. Where
/// portions overlap, "needs revision" wins over "solid".
List<(AyahRange, Strength)> importRanges(
  Map<ImportPortion, Strength> portions,
) {
  RangeSet of(Strength strength) => RangeSet([
    for (final MapEntry(:key, :value) in portions.entries)
      if (value == strength) key.range,
  ]);
  final weak = of(Strength.weak);
  final solid = of(Strength.solid).subtract(weak);
  return [
    for (final r in solid.ranges) (r, Strength.solid),
    for (final r in weak.ranges) (r, Strength.weak),
  ]..sort((a, b) => a.$1.start.compareTo(b.$1.start));
}
