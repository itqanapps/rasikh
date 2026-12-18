// User story 2: 7 juz already memorized, a 30-day rotation over established
// material, and memorization continuing with near revision (starter preset).
import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday
  final plan = PlanPreset.starter.build(
    id: 'p',
    name: 'story 2',
    createdAt: start,
  );
  const rotationId = 'p.rotation';

  // Juz 24-30: pages 462-604, 143 pages.
  final log = Log()..imported(start, juz(24, 30));
  final days = log.run(plan, start, 35);
  Task far(int day) => farTask(days[day])!;
  FarTaskInfo info(int day) => far(day).info as FarTaskInfo;

  test('the rotation starts at the beginning of juz 24', () {
    expect(far(0).ranges.first, idx(39, 32));
    expect(madaniLayout.pageOf(far(0).ranges.first), 462);
    expect(info(0).poolPages, closeTo(143, 1e-9));
    // 143 / 30 pages per day.
    expect(info(0).stepPages, closeTo(143 / 30, 1e-9));
    expect(info(0).cycleLength, 30);
  });

  test('tasks follow each other and end on surah or page ends', () {
    expect(far(0).ranges, RangeSet.single(span(39, 32, 39, 75)));
    expect(far(1).ranges, RangeSet.single(span(40, 1, 40, 40)));
    expect(far(2).ranges, RangeSet.single(span(40, 41, 40, 85)));
    expect(far(3).ranges, RangeSet.single(surah(41)));
    for (var i = 0; i < 26; i++) {
      final end = far(i).ranges.last;
      expect(
        madaniLayout.isUnitEnd(QuranDivision.surah, end) ||
            madaniLayout.isUnitEnd(QuranDivision.page, end),
        isTrue,
        reason: 'day $i',
      );
      expect(far(i + 1).ranges.first, greaterThan(end));
    }
  });

  test('the first cycle covers all 7 juz within 30 days', () {
    final cycleOne = [
      for (var i = 0; i < 30; i++)
        if (info(i).cycle == 1) far(i).ranges,
    ];
    final covered = cycleOne.fold(RangeSet.empty, (a, b) => a.union(b));
    expect(
      covered.intersect(RangeSet.single(juz(24, 30))),
      RangeSet.single(juz(24, 30)),
    );
    expect(cycleOne.length, lessThanOrEqualTo(30));
  });

  test('new memorization joins the rotation once established', () {
    // Day 1: al-Fatiha 1-5 memorized; it leaves the near windows a week later.
    expect(info(0).poolPages, closeTo(143, 1e-9));
    expect(info(10).poolPages, greaterThan(143));
    // The second cycle starts at the start of the Quran with that material.
    final second = days.indexWhere(
      (day) => (farTask(day)!.info as FarTaskInfo).cycle == 2,
    );
    expect(second, inInclusiveRange(25, 30));
    expect(far(second).ranges.first, 1);
    expect(info(second).cycleStart, start.addDays(second));
  });

  test('new memorization and near revision continue every day', () {
    expect(
      days[0].taskFor(Track.newMemorization)!.ranges,
      RangeSet.single(span(1, 1, 1, 5)),
    );
    expect(
      days[9].taskFor(Track.newMemorization)!.ranges,
      RangeSet.single(span(2, 36, 2, 40)),
    );
    expect(
      days[9].taskFor(Track.near)!.ranges,
      RangeSet.single(span(2, 21, 2, 35)),
    );
    // Friday 2027-01-08 adds the last 7 days.
    expect(days[6].taskFor(Track.near)!.ruleIds, ['p.near', 'p.weekly']);
    expect(
      days[6].taskFor(Track.near)!.ranges,
      RangeSet.single(span(1, 1, 2, 20)),
    );
  });

  test('item states after five weeks', () {
    final states = deriveStates(plan, log.events, start.addDays(34));
    expect(states.unitState(QuranDivision.juz, 30), UnitState.established);
    expect(states.stateOf(idx(1, 1)), ItemState.established);
    expect(states.unitState(QuranDivision.surah, 2), UnitState.partial);
    expect(farTask(days[34], rotationId), isNotNull);
  });
}
