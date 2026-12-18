import '../quran/ayah_range.dart';
import '../quran/quran.dart';

/// An ordered body of material that can be memorized, whose items are
/// addressed by an index `1..itemCount`.
///
/// The Quran (items = ayahs) is the only collection for now; the engine's
/// ranges and event log are expressed in item indices so other materials can
/// be added later.
abstract interface class Collection {
  /// Stable identifier stored with data.
  String get id;

  /// Number of items.
  int get itemCount;

  /// Range covering every item.
  AyahRange get all;
}

/// The Quran as a collection of 6236 ayahs.
final class QuranCollection implements Collection {
  /// Creates the collection; prefer [quranCollection].
  const QuranCollection();

  @override
  String get id => 'quran';

  @override
  int get itemCount => Quran.ayahCount;

  @override
  AyahRange get all => Quran.all;
}

/// Shared instance of the Quran collection.
const Collection quranCollection = QuranCollection();
