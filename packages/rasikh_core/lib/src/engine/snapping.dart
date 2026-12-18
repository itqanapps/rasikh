import 'dart:typed_data';

import '../plan/plan.dart';
import '../quran/ayah_range.dart';
import '../quran/mushaf_layout.dart';
import '../quran/quran.dart';
import '../quran/range_set.dart';

const _epsilon = 1e-9;

/// A rotation cycle's material in revision order, with cumulative page
/// positions: `positions[i]` is the page weight before `ayahs[i]`, and
/// `positions[length]` is the total.
final class CycleOrder {
  /// Lays out [ranges] in the given order.
  CycleOrder(Iterable<AyahRange> ranges, this.layout) {
    for (final r in ranges) {
      for (var a = r.start; a <= r.end; a++) {
        _index[a] = ayahs.length;
        ayahs.add(a);
        positions.add(positions.last + layout.ayahWeight(a));
      }
    }
  }

  /// Layout used for page weights and units.
  final MushafLayout layout;

  /// Ayahs in revision order.
  final List<int> ayahs = [];

  /// Cumulative page positions (one more entry than [ayahs]).
  final List<double> positions = [0];

  final _index = Int32List(Quran.ayahCount + 1)
    ..fillRange(0, Quran.ayahCount + 1, -1);

  /// Number of ayahs.
  int get length => ayahs.length;

  /// Total page weight.
  double get total => positions.last;

  /// Index just after the last ayah of [range] in this order. If [range]
  /// holds none of it, the index of the first ayah after `range.end`, or
  /// [length] if there is none.
  int endIndexAfter(AyahRange range) {
    var best = -1;
    for (var a = range.start; a <= range.end; a++) {
      if (_index[a] > best) best = _index[a];
    }
    if (best >= 0) return best + 1;
    for (var i = 0; i < length; i++) {
      if (ayahs[i] > range.end) return i;
    }
    return length;
  }

  /// The ayahs from index [start] to [end] (inclusive) as a range set.
  RangeSet slice(int start, int end) =>
      RangeSet.fromAyahs(ayahs.getRange(start, end + 1));

  /// Whether the unit of [division] ends at index [i]: the next ayah in this
  /// order belongs to another unit, or there is none. Gaps in the material
  /// therefore count as boundaries.
  bool isUnitEnd(QuranDivision division, int i) =>
      i == length - 1 ||
      layout.unitOf(division, ayahs[i]) !=
          layout.unitOf(division, ayahs[i + 1]);
}

/// Chooses where a task starting at index [start] of [order] ends, aiming at
/// cumulative position [target]; returns the index of its last ayah.
///
/// The raw end is the first ayah whose end position reaches [target]. It is
/// snapped to the [boundary] end closest to [target] within ±[window] pages
/// (ties go to the later one); failing that, to the closest page end in that
/// window; otherwise the raw end is kept. The end of [order] is a boundary
/// only when [target] reaches it, so a task never finishes the cycle early,
/// and a target at the end finishes exactly there.
int snapEnd(
  CycleOrder order, {
  required int start,
  required double target,
  required double window,
  required Boundary boundary,
}) {
  final positions = order.positions;
  var rawEnd = order.length - 1;
  for (var i = start; i < order.length; i++) {
    if (positions[i + 1] >= target - _epsilon) {
      rawEnd = i;
      break;
    }
  }

  final division = switch (boundary) {
    Boundary.ayah => null,
    Boundary.page => QuranDivision.page,
    Boundary.rub => QuranDivision.rub,
    Boundary.hizb => QuranDivision.hizb,
    Boundary.surah => QuranDivision.surah,
  };
  if (division == null) return rawEnd;

  final last = target >= order.total - _epsilon
      ? order.length
      : order.length - 1;
  int? closest(QuranDivision division) {
    int? best;
    var bestDistance = double.infinity;
    for (var i = start; i < last; i++) {
      if (positions[i] > target + window + _epsilon) break;
      final distance = (positions[i + 1] - target).abs();
      if (distance > window + _epsilon || !order.isUnitEnd(division, i)) {
        continue;
      }
      if (distance <= bestDistance + _epsilon) {
        best = i;
        bestDistance = distance;
      }
    }
    return best;
  }

  return closest(division) ??
      (division == QuranDivision.page ? null : closest(QuranDivision.page)) ??
      rawEnd;
}
