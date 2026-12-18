/// An inclusive range of global ayah indices `[start, end]`.
final class AyahRange {
  /// Creates the range `[start, end]`; requires `1 <= start <= end`.
  const AyahRange(this.start, this.end)
    : assert(start >= 1, 'start must be >= 1'),
      assert(start <= end, 'start must not exceed end');

  /// A range covering a single ayah.
  const AyahRange.single(int index) : this(index, index);

  /// First ayah index (inclusive).
  final int start;

  /// Last ayah index (inclusive).
  final int end;

  /// Number of ayahs in the range.
  int get length => end - start + 1;

  /// Whether [index] lies inside the range.
  bool contains(int index) => index >= start && index <= end;

  /// Whether [other] lies entirely inside this range.
  bool covers(AyahRange other) => other.start >= start && other.end <= end;

  /// Whether the two ranges share at least one ayah.
  bool overlaps(AyahRange other) => start <= other.end && other.start <= end;

  /// The common part of the two ranges, or null if they do not overlap.
  AyahRange? intersect(AyahRange other) {
    if (!overlaps(other)) return null;
    return AyahRange(
      start > other.start ? start : other.start,
      end < other.end ? end : other.end,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AyahRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '[$start-$end]';
}
