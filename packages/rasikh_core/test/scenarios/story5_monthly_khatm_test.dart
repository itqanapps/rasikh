// User story 5: the whole Quran memorized, no new memorization, a daily
// rotation over everything that completes in 30 days (monthly khatm preset).
import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02');
  final plan = PlanPreset.monthlyKhatm.build(
    id: 'p',
    name: 'story 5',
    createdAt: start,
  );
  final log = Log()..imported(start, Quran.all);
  final days = log.run(plan, start, 61);
  Task far(int day) => farTask(days[day])!;
  FarTaskInfo info(int day) => far(day).info as FarTaskInfo;

  test('only far revision, about 20 pages a day', () {
    for (final day in days) {
      expect(day.tasks.map((t) => t.track), [Track.far]);
    }
    expect(info(0).stepPages, closeTo(604 / 30, 1e-9));
    expect(far(0).ranges, RangeSet.single(pages(1, 20)));
    // Al-Baqarah's end (page 49) is within half a step of 40.3 pages.
    expect(far(1).ranges, RangeSet.single(span(2, 135, 2, 286)));
    expect(far(25).ranges, RangeSet.single(span(46, 1, 51, 60)));
  });

  test('snapping errors do not accumulate', () {
    const step = 604 / 30;
    for (var k = 1; k <= 30; k++) {
      final end = madaniLayout.pageWeight(
        RangeSet.of(1, far(k - 1).ranges.last),
      );
      expect(end, closeTo(k * step, step / 2), reason: 'day $k');
    }
  });

  test('the whole Quran is revised in exactly 30 days', () {
    final cycleOne = [
      for (var i = 0; i < 30; i++)
        if (info(i).cycle == 1) far(i).ranges,
    ];
    expect(cycleOne, hasLength(30));
    expect(info(29).cycleDay, 30);
    expect(
      cycleOne.fold(RangeSet.empty, (a, b) => a.union(b)),
      RangeSet.single(Quran.all),
    );
    expect(cycleOne.fold(0, (n, r) => n + r.size), Quran.ayahCount);
    expect(cycleOne.last.last, Quran.ayahCount);
  });

  test('cycles repeat from al-Fatiha', () {
    final secondStart = days.indexWhere(
      (day) => (farTask(day)!.info as FarTaskInfo).cycle == 2,
    );
    expect(secondStart, 30);
    expect(far(secondStart).ranges, RangeSet.single(pages(1, 20)));
    expect(info(secondStart).cycleStart, start.addDays(secondStart));
    final third = days.indexWhere(
      (day) => (farTask(day)!.info as FarTaskInfo).cycle == 3,
    );
    expect(third - secondStart, secondStart);
  });

  test('everything stays established while the rotation runs', () {
    final states = deriveStates(plan, log.events, start.addDays(59));
    expect(states.counts()[ItemState.established], Quran.ayahCount);
    expect(states.unitState(QuranDivision.juz, 1), UnitState.established);
  });
}
