// User story 1: daily revision of what was memorized on the last 3
// memorization days, plus a Friday revision of the last 7 calendar days.
import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday
  final plan = Plan(
    id: 'p',
    name: 'story 1',
    newTrack: const NewTrack(enabled: true, unit: AmountUnit.ayahs, value: 5),
    rules: [
      near('daily', const MemDaysSelector(3), createdAt: start),
      near(
        'friday',
        const CalDaysSelector(7),
        cadence: const WeekdaysCadence({DateTime.friday}),
        createdAt: start,
      ),
    ],
    createdAt: start,
  );

  // Three weeks; the user never memorizes on Wednesdays.
  final log = Log();
  final days = log.run(
    plan,
    start,
    21,
    doTask: (date, task) =>
        !(task.track == Track.newMemorization &&
            date.weekday == DateTime.wednesday),
  );
  DayPlan on(String iso) => days.firstWhere((day) => day.date == d(iso));
  RangeSet? newOn(String iso) => on(iso).taskFor(Track.newMemorization)?.ranges;
  Task? nearOn(String iso) => on(iso).taskFor(Track.near);

  test('first day: only new memorization', () {
    expect(newOn('2027-01-02'), RangeSet.single(span(1, 1, 1, 5)));
    expect(nearOn('2027-01-02'), isNull);
  });

  test('new memorization continues where the user stopped', () {
    expect(newOn('2027-01-03'), RangeSet.single(span(1, 6, 1, 7)));
    expect(newOn('2027-01-04'), RangeSet.single(span(2, 1, 2, 5)));
    // Not done on Wednesday, so suggested again on Thursday.
    expect(newOn('2027-01-06'), RangeSet.single(span(2, 11, 2, 15)));
    expect(newOn('2027-01-07'), RangeSet.single(span(2, 11, 2, 15)));
  });

  test('daily near revision covers the last 3 memorization days', () {
    expect(nearOn('2027-01-03')!.ranges, RangeSet.single(span(1, 1, 1, 5)));
    expect(nearOn('2027-01-05')!.ranges, RangeSet.single(span(1, 1, 2, 5)));
    expect(nearOn('2027-01-06')!.ranges, RangeSet.single(span(1, 6, 2, 10)));
    expect(nearOn('2027-01-06')!.ruleIds, ['daily']);
  });

  test('a day without memorization does not shrink the window', () {
    // Wednesday had no memorization: Thursday revises the same 3 days.
    expect(nearOn('2027-01-07')!.ranges, nearOn('2027-01-06')!.ranges);
  });

  test('Fridays add the last 7 calendar days', () {
    final friday = nearOn('2027-01-08')!;
    expect(friday.ruleIds, ['daily', 'friday']);
    expect(friday.ranges, RangeSet.single(span(1, 1, 2, 15)));

    final nextFriday = nearOn('2027-01-15')!;
    // Memorized Jan 8-14 (no memorization on Wednesday Jan 13).
    expect(nextFriday.ranges, RangeSet.single(span(2, 16, 2, 45)));
    expect(nearOn('2027-01-22')!.ranges, RangeSet.single(span(2, 46, 2, 75)));
  });

  test('outside Fridays only the daily rule applies', () {
    expect(nearOn('2027-01-09')!.ruleIds, ['daily']);
    expect(nearOn('2027-01-09')!.ranges, RangeSet.single(span(2, 6, 2, 20)));
  });

  test('material out of every window becomes established', () {
    final states = deriveStates(plan, log.events, d('2027-01-22'));
    expect(states.stateOf(idx(1, 1)), ItemState.established);
    expect(states.stateOf(idx(2, 70)), ItemState.consolidating);
    expect(states.unitState(QuranDivision.surah, 1), UnitState.established);
    expect(states.unitState(QuranDivision.surah, 2), UnitState.partial);
  });
}
