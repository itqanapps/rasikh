import 'ayah_range.dart';

/// An immutable set of ayah indices stored as sorted, non-overlapping,
/// non-adjacent ranges.
final class RangeSet {
  /// Creates a normalized set from any ranges (overlapping, adjacent or
  /// unsorted ranges are merged).
  factory RangeSet(Iterable<AyahRange> ranges) {
    final sorted = ranges.toList()..sort((a, b) => a.start.compareTo(b.start));
    final merged = <AyahRange>[];
    for (final r in sorted) {
      if (merged.isNotEmpty && r.start <= merged.last.end + 1) {
        final last = merged.removeLast();
        merged.add(AyahRange(last.start, r.end > last.end ? r.end : last.end));
      } else {
        merged.add(r);
      }
    }
    return RangeSet._(List.unmodifiable(merged));
  }

  /// A set containing one range.
  factory RangeSet.single(AyahRange range) =>
      RangeSet._(List.unmodifiable([range]));

  /// A set containing the ayahs `start..end`.
  factory RangeSet.of(int start, int end) =>
      RangeSet.single(AyahRange(start, end));

  /// A set built from individual ayah indices (in any order).
  factory RangeSet.fromAyahs(Iterable<int> ayahs) =>
      RangeSet([for (final a in ayahs) AyahRange.single(a)]);

  const RangeSet._(this.ranges);

  /// The empty set.
  static const RangeSet empty = RangeSet._([]);

  /// The normalized ranges, ascending.
  final List<AyahRange> ranges;

  /// Whether the set contains no ayahs.
  bool get isEmpty => ranges.isEmpty;

  /// Whether the set contains at least one ayah.
  bool get isNotEmpty => ranges.isNotEmpty;

  /// Number of ayahs in the set.
  int get size => ranges.fold(0, (sum, r) => sum + r.length);

  /// Smallest ayah index in the set. The set must not be empty.
  int get first => ranges.first.start;

  /// Largest ayah index in the set. The set must not be empty.
  int get last => ranges.last.end;

  /// All ayah indices, ascending.
  Iterable<int> get ayahs sync* {
    for (final r in ranges) {
      for (var a = r.start; a <= r.end; a++) {
        yield a;
      }
    }
  }

  /// Whether [index] is in the set.
  bool contains(int index) => _rangeIndexOf(index) != null;

  /// Whether every ayah of [range] is in the set.
  bool containsRange(AyahRange range) {
    final i = _rangeIndexOf(range.start);
    return i != null && ranges[i].end >= range.end;
  }

  /// Smallest ayah in the set that is `>= index`, or null.
  int? firstAtOrAfter(int index) {
    for (final r in ranges) {
      if (r.end >= index) return r.start > index ? r.start : index;
    }
    return null;
  }

  /// Ayahs in either set.
  RangeSet union(RangeSet other) => RangeSet([...ranges, ...other.ranges]);

  /// Ayahs in both sets.
  RangeSet intersect(RangeSet other) {
    final result = <AyahRange>[];
    var i = 0;
    var j = 0;
    while (i < ranges.length && j < other.ranges.length) {
      final a = ranges[i];
      final b = other.ranges[j];
      final common = a.intersect(b);
      if (common != null) result.add(common);
      if (a.end < b.end) {
        i++;
      } else {
        j++;
      }
    }
    return RangeSet._(List.unmodifiable(result));
  }

  /// Ayahs in this set but not in [other].
  RangeSet subtract(RangeSet other) {
    final result = <AyahRange>[];
    var j = 0;
    for (final r in ranges) {
      var start = r.start;
      while (j < other.ranges.length && other.ranges[j].end < start) {
        j++;
      }
      var k = j;
      while (start <= r.end) {
        if (k >= other.ranges.length || other.ranges[k].start > r.end) {
          result.add(AyahRange(start, r.end));
          break;
        }
        final cut = other.ranges[k];
        if (cut.start > start) result.add(AyahRange(start, cut.start - 1));
        start = cut.end + 1;
        k++;
      }
    }
    return RangeSet._(List.unmodifiable(result));
  }

  int? _rangeIndexOf(int index) {
    var lo = 0;
    var hi = ranges.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final r = ranges[mid];
      if (index < r.start) {
        hi = mid - 1;
      } else if (index > r.end) {
        lo = mid + 1;
      } else {
        return mid;
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (other is! RangeSet || other.ranges.length != ranges.length) {
      return false;
    }
    for (var i = 0; i < ranges.length; i++) {
      if (ranges[i] != other.ranges[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(ranges);

  @override
  String toString() => 'RangeSet(${ranges.join(', ')})';
}
