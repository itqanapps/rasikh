// User story 3: a fixed number of pages a day over imported material; the
// cycle length is computed.
import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02');
  final plan = Plan(
    id: 'p',
    name: 'story 3',
    rules: [
      rotation(
        'r',
        const FixedAmount(10),
        selector: const EstablishedSelector(),
        createdAt: start,
      ),
    ],
    createdAt: start,
  );

  // Juz 1-5: pages 1-101.
  final pool = RangeSet.single(juz(1, 5));
  final log = Log()..imported(start, juz(1, 5));
  final days = log.run(plan, start, 28);
  Task far(int day) => farTask(days[day])!;
  FarTaskInfo info(int day) => far(day).info as FarTaskInfo;

  test('cycle length is ceil(101 / 10) = 11 days', () {
    expect(info(0).poolPages, closeTo(101, 1e-9));
    expect(info(0).stepPages, 10);
    expect(info(0).cycleLength, 11);
  });

  test('about 10 pages a day, snapped to surah or page ends', () {
    expect(far(0).ranges, RangeSet.single(pages(1, 10)));
    expect(far(1).ranges, RangeSet.single(pages(11, 20)));
    // Al-Baqarah ends on page 49, one page short of 10.
    expect(far(4).ranges, RangeSet.single(pages(41, 49)));
    expect(far(5).ranges, RangeSet.single(pages(50, 59)));
    for (var i = 0; i < 28; i++) {
      expect(far(i).pages, inInclusiveRange(5, 15), reason: 'day $i');
    }
  });

  test('the cycle finishes on its 11th and last day', () {
    expect(far(9).ranges, RangeSet.single(pages(87, 96)));
    expect(far(10).ranges, RangeSet.single(pages(97, 101)));
    expect(info(10).cycleDay, 11);
    expect(info(11).cycle, 2);
    expect(far(11).ranges, RangeSet.single(pages(1, 10)));
  });

  test('each cycle covers the pool exactly once, then restarts', () {
    final cycles = <int, List<RangeSet>>{};
    for (var i = 0; i < 28; i++) {
      cycles.putIfAbsent(info(i).cycle, () => []).add(far(i).ranges);
    }
    for (final cycle in [1, 2]) {
      final ranges = cycles[cycle]!;
      final union = ranges.fold(RangeSet.empty, (a, b) => a.union(b));
      expect(union, pool, reason: 'cycle $cycle');
      expect(ranges.fold(0, (n, r) => n + r.size), pool.size);
      expect(ranges.length, lessThanOrEqualTo(11));
    }
    final secondStart = days.indexWhere(
      (day) => (farTask(day)!.info as FarTaskInfo).cycle == 2,
    );
    expect(far(secondStart).ranges, RangeSet.single(pages(1, 10)));
    expect(info(secondStart).cycleDay, 1);
  });
}
