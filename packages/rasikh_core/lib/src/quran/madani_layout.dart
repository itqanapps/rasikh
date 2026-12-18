import 'madani_data.g.dart';
import 'mushaf_layout.dart';
import 'quran.dart';

/// The Madani mushaf (King Fahd Complex print, 604 pages).
final class MadaniLayout extends MushafLayout {
  /// Creates the layout; prefer the shared [madaniLayout] instance.
  const MadaniLayout();

  static final List<int> _hizbStarts = List.unmodifiable([
    for (var i = 0; i < madaniRubStarts.length; i += 4) madaniRubStarts[i],
  ]);

  @override
  String get id => 'madani604';

  @override
  List<int> unitStarts(QuranDivision division) => switch (division) {
    QuranDivision.surah => Quran.surahStarts,
    QuranDivision.juz => madaniJuzStarts,
    QuranDivision.hizb => _hizbStarts,
    QuranDivision.rub => madaniRubStarts,
    QuranDivision.page => madaniPageStarts,
  };
}

/// Shared instance of the Madani 604-page layout (the default layout).
const MushafLayout madaniLayout = MadaniLayout();
