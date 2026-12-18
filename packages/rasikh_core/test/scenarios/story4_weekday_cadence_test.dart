// User story 4: like stories 2 and 3 but revising only on some weekdays; the
// cycle's amount is spread over the active days only.
import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday
  // Sunday to Thursday.
  const workWeek = WeekdaysCadence({7, 1, 2, 3, 4});
  final plan = Plan(
    id: 'p',
    name: 'story 4',
    rules: [
      rotation('r', const FixedCycle(14), cadence: workWeek, createdAt: start),
    ],
    missedPolicy: MissedPolicy.spread,
    createdAt: start,
  );

  // Juz 26-30 (from 46:1 on page 502): 102.5 pages. Tuesday Jan 12 is missed.
  final missed = d('2027-01-12');
  final log = Log()..imported(start, juz(26, 30));
  final days = log.run(plan, start, 30, doTask: (date, _) => date != missed);
  DayPlan on(String iso) => days.firstWhere((day) => day.date == d(iso));
  FarTaskInfo info(String iso) => farTask(on(iso))!.info as FarTaskInfo;

  test('no tasks on Fridays and Saturdays', () {
    for (final day in days) {
      final active = workWeek.weekdays.contains(day.date.weekday);
      expect(farTask(day) != null, active, reason: '${day.date}');
    }
  });

  test('the cycle is spread over its 10 active days', () {
    expect(info('2027-01-03').poolPages, closeTo(102.5, 1e-9));
    expect(info('2027-01-03').stepPages, closeTo(10.25, 1e-9));
    expect(
      farTask(on('2027-01-03'))!.ranges,
      RangeSet.single(span(46, 1, 47, 38)),
    );
    expect(
      farTask(on('2027-01-04'))!.ranges,
      RangeSet.single(span(48, 1, 50, 45)),
    );
  });

  test('a missed day raises the amount for the remaining active days', () {
    expect(info('2027-01-13').missedDays, 1);
    // 31 pages left over Wednesday and Thursday.
    expect(info('2027-01-13').remainingPages, closeTo(31, 0.01));
    expect(info('2027-01-13').targetPages, closeTo(15.5, 0.01));
    expect(
      farTask(on('2027-01-13'))!.ranges,
      RangeSet.single(span(73, 1, 83, 36)),
    );
    // The cycle still ends on its last active day.
    expect(
      farTask(on('2027-01-14'))!.ranges,
      RangeSet.single(span(84, 1, 114, 6)),
    );
  });

  test('the next cycle starts on the next active day', () {
    final next = info('2027-01-17');
    expect(next.cycle, 2);
    expect(next.cycleStart, d('2027-01-17'));
    expect(farTask(on('2027-01-17'))!.ranges.first, idx(46, 1));
    expect(info('2027-01-31').cycle, 3);
  });
}
