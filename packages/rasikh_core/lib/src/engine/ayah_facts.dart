import 'dart:typed_data';

import '../log/event.dart';
import '../quran/quran.dart';
import '../quran/range_set.dart';

/// How an ayah most recently entered the memorized set.
enum Acquisition {
  /// Not memorized.
  none,

  /// A `Memorized` event.
  memorized,

  /// An `Imported` event with strength solid.
  importedSolid,

  /// An `Imported` event with strength weak.
  importedWeak,
}

/// Per-ayah facts obtained by replaying events in order.
final class AyahFacts {
  /// Replays [sorted] events (all of them are applied).
  AyahFacts(List<Event> sorted) {
    for (final e in sorted) {
      if (e is! RangeEvent) continue;
      final day = e.date.epochDay;
      final kind = switch (e) {
        Memorized() => Acquisition.memorized,
        Imported(strength: Strength.solid) => Acquisition.importedSolid,
        Imported(strength: Strength.weak) => Acquisition.importedWeak,
        Unmarked() => Acquisition.none,
        Revised() => null,
      };
      for (var a = e.range.start; a <= e.range.end; a++) {
        if (kind == null) {
          _revised[a] = 1;
        } else {
          _acquisition[a] = kind.index;
          _revised[a] = 0;
        }
        if (kind != Acquisition.none && day > _lastTouched[a]) {
          _lastTouched[a] = day;
        }
      }
    }
  }

  static const int _never = -0x7fffffff;

  final _acquisition = Uint8List(Quran.ayahCount + 1);
  final _revised = Uint8List(Quran.ayahCount + 1);
  final _lastTouched = Int32List(Quran.ayahCount + 1)
    ..fillRange(0, Quran.ayahCount + 1, _never);

  /// How ayah [a] was last acquired ([Acquisition.none] if not memorized).
  Acquisition acquisitionOf(int a) => Acquisition.values[_acquisition[a]];

  /// Whether ayah [a] is memorized.
  bool isMemorized(int a) => _acquisition[a] != 0;

  /// Whether ayah [a] was revised after it was last acquired.
  bool revisedSinceAcquired(int a) => _revised[a] == 1;

  /// Epoch day of the latest memorized/imported/revised event covering [a],
  /// or null if none.
  int? lastTouched(int a) => _lastTouched[a] == _never ? null : _lastTouched[a];

  /// Ayahs satisfying [test], as a range set.
  RangeSet where(bool Function(int ayah) test) {
    final ayahs = <int>[
      for (var a = 1; a <= Quran.ayahCount; a++)
        if (test(a)) a,
    ];
    return RangeSet.fromAyahs(ayahs);
  }
}
