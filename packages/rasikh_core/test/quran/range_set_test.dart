import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

RangeSet rs(List<List<int>> ranges) =>
    RangeSet([for (final r in ranges) AyahRange(r[0], r[1])]);

void main() {
  group('AyahRange', () {
    test('basics', () {
      const r = AyahRange(5, 10);
      expect(r.length, 6);
      expect(r.contains(5), isTrue);
      expect(r.contains(11), isFalse);
      expect(r.covers(const AyahRange(6, 10)), isTrue);
      expect(r.overlaps(const AyahRange(10, 12)), isTrue);
      expect(r.overlaps(const AyahRange(11, 12)), isFalse);
      expect(r.intersect(const AyahRange(8, 20)), const AyahRange(8, 10));
      expect(r.intersect(const AyahRange(11, 20)), isNull);
    });
  });

  group('RangeSet', () {
    test('normalizes overlapping, adjacent and unsorted ranges', () {
      final set = rs([
        [20, 30],
        [1, 5],
        [6, 8],
        [25, 40],
        [50, 50],
      ]);
      expect(set.ranges, const [
        AyahRange(1, 8),
        AyahRange(20, 40),
        AyahRange(50, 50),
      ]);
      expect(set.size, 8 + 21 + 1);
      expect(set.first, 1);
      expect(set.last, 50);
    });

    test('empty set', () {
      expect(RangeSet.empty.isEmpty, isTrue);
      expect(RangeSet.empty.size, 0);
      expect(RangeSet([]), RangeSet.empty);
      expect(RangeSet.empty.contains(1), isFalse);
      expect(RangeSet.empty.firstAtOrAfter(1), isNull);
    });

    test('contains and containsRange', () {
      final set = rs([
        [1, 5],
        [10, 20],
      ]);
      expect(set.contains(5), isTrue);
      expect(set.contains(6), isFalse);
      expect(set.contains(10), isTrue);
      expect(set.containsRange(const AyahRange(11, 20)), isTrue);
      expect(set.containsRange(const AyahRange(4, 10)), isFalse);
    });

    test('firstAtOrAfter', () {
      final set = rs([
        [1, 5],
        [10, 20],
      ]);
      expect(set.firstAtOrAfter(3), 3);
      expect(set.firstAtOrAfter(6), 10);
      expect(set.firstAtOrAfter(21), isNull);
    });

    test('union', () {
      expect(
        rs([
          [1, 5],
        ]).union(
          rs([
            [6, 9],
            [20, 25],
          ]),
        ),
        rs([
          [1, 9],
          [20, 25],
        ]),
      );
    });

    test('intersect', () {
      final a = rs([
        [1, 10],
        [20, 30],
        [40, 50],
      ]);
      final b = rs([
        [5, 25],
        [28, 45],
      ]);
      expect(
        a.intersect(b),
        rs([
          [5, 10],
          [20, 25],
          [28, 30],
          [40, 45],
        ]),
      );
      expect(a.intersect(RangeSet.empty), RangeSet.empty);
    });

    test('subtract', () {
      final a = rs([
        [1, 10],
        [20, 30],
      ]);
      expect(
        a.subtract(
          rs([
            [3, 4],
            [8, 22],
            [30, 30],
          ]),
        ),
        rs([
          [1, 2],
          [5, 7],
          [23, 29],
        ]),
      );
      expect(a.subtract(RangeSet.empty), a);
      expect(
        a.subtract(
          rs([
            [1, 100],
          ]),
        ),
        RangeSet.empty,
      );
      expect(RangeSet.empty.subtract(a), RangeSet.empty);
    });

    test('subtract with one cut spanning several ranges', () {
      final a = rs([
        [1, 5],
        [10, 15],
        [20, 25],
      ]);
      expect(
        a.subtract(
          rs([
            [3, 22],
          ]),
        ),
        rs([
          [1, 2],
          [23, 25],
        ]),
      );
    });

    test('algebra agrees with a per-ayah model', () {
      final a = rs([
        [1, 7],
        [15, 40],
        [60, 61],
        [90, 120],
      ]);
      final b = rs([
        [5, 16],
        [39, 70],
        [100, 100],
        [118, 130],
      ]);
      final sa = a.ayahs.toSet();
      final sb = b.ayahs.toSet();
      expect(a.union(b).ayahs.toSet(), sa.union(sb));
      expect(a.intersect(b).ayahs.toSet(), sa.intersection(sb));
      expect(a.subtract(b).ayahs.toSet(), sa.difference(sb));
      expect(b.subtract(a).ayahs.toSet(), sb.difference(sa));
    });

    test('fromAyahs groups consecutive ayahs', () {
      expect(
        RangeSet.fromAyahs([5, 1, 2, 3, 7]),
        rs([
          [1, 3],
          [5, 5],
          [7, 7],
        ]),
      );
    });
  });
}
