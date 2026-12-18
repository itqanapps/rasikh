import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday

  Plan planWith(List<RestDay> restDays) => Plan(
    id: 'p',
    name: 'rest',
    newTrack: const NewTrack(enabled: true),
    rules: [
      near('n', const MemDaysSelector(3), createdAt: start),
      rotation('r', const FixedCycle(30), createdAt: start),
    ],
    restDays: restDays,
    createdAt: start,
  );

  Log history() => Log()
    ..imported(start, juz(30))
    ..memorized(start, span(2, 1, 2, 5));

  Set<Track> tracksOn(Plan plan, LocalDate date, {int hijriOffset = 0}) => {
    for (final t in buildDayPlan(
      plan,
      history().events,
      date,
      hijriOffset: hijriOffset,
    ).tasks)
      t.track,
  };

  final next = start.addDays(1);

  test('a normal day has all tracks', () {
    expect(tracksOn(planWith(const []), next), Track.values.toSet());
  });

  test('a full rest day has no tasks', () {
    final plan = planWith([RestDay(id: 'x', kind: DateRest(next))]);
    final day = buildDayPlan(plan, history().events, next);
    expect(day.restScope, RestScope.all);
    expect(day.tasks, isEmpty);
  });

  test('a new-only rest day keeps revision', () {
    final plan = planWith([
      RestDay(id: 'x', kind: DateRest(next), scope: RestScope.newOnly),
    ]);
    final day = buildDayPlan(plan, history().events, next);
    expect(day.restScope, RestScope.newOnly);
    expect(tracksOn(plan, next), {Track.near, Track.far});
  });

  test('a full rest entry wins over a new-only one', () {
    final plan = planWith([
      RestDay(id: 'a', kind: DateRest(next), scope: RestScope.newOnly),
      const RestDay(id: 'b', kind: WeekdayRest(DateTime.sunday)),
    ]);
    expect(buildDayPlan(plan, history().events, next).restScope, RestScope.all);
  });

  test('weekly and date-range rest days', () {
    final plan = planWith([
      const RestDay(id: 'fri', kind: WeekdayRest(DateTime.friday)),
      RestDay(
        id: 'trip',
        kind: DateRangeRest(start.addDays(2), start.addDays(3)),
      ),
    ]);
    final events = history().events;
    expect(
      buildDayPlan(plan, events, start.addDays(6)).restScope,
      RestScope.all,
    );
    expect(
      buildDayPlan(plan, events, start.addDays(2)).restScope,
      RestScope.all,
    );
    expect(
      buildDayPlan(plan, events, start.addDays(3)).restScope,
      RestScope.all,
    );
    expect(buildDayPlan(plan, events, start.addDays(4)).restScope, isNull);
  });

  group('Hijri rest days', () {
    final ramadan = planWith([
      const RestDay(
        id: 'ramadan',
        kind: HijriAnnualRest(month: 9, fromDay: 1, toDay: 30),
        scope: RestScope.newOnly,
      ),
      const RestDay(
        id: 'eid',
        kind: HijriAnnualRest(month: 10, fromDay: 1, toDay: 3),
      ),
    ]);

    test('Ramadan pauses new memorization only, Eid pauses everything', () {
      // Ramadan 1448 starts 2027-02-08; Eid al-Fitr 2027-03-09.
      expect(tracksOn(ramadan, d('2027-02-07')), Track.values.toSet());
      expect(tracksOn(ramadan, d('2027-02-08')), {Track.near, Track.far});
      expect(tracksOn(ramadan, d('2027-03-08')), {Track.near, Track.far});
      expect(tracksOn(ramadan, d('2027-03-09')), isEmpty);
      expect(tracksOn(ramadan, d('2027-03-11')), isEmpty);
      expect(tracksOn(ramadan, d('2027-03-12')), Track.values.toSet());
    });

    test('the Hijri offset moves the rest days', () {
      expect(tracksOn(ramadan, d('2027-02-07'), hijriOffset: 1), {
        Track.near,
        Track.far,
      });
      expect(
        tracksOn(ramadan, d('2027-02-08'), hijriOffset: -1),
        Track.values.toSet(),
      );
    });

    test('Hijri month day', () {
      final plan = planWith([
        const RestDay(
          id: 'first',
          kind: MonthDayRest(1, calendar: CalendarSystem.hijri),
        ),
      ]);
      expect(tracksOn(plan, d('2027-02-08')), isEmpty);
      expect(tracksOn(plan, d('2027-02-09')), Track.values.toSet());
    });
  });

  test('rotation amount ignores full rest days', () {
    final plan = Plan(
      id: 'p',
      name: 'rest',
      rules: [rotation('r', const FixedCycle(10), createdAt: start)],
      restDays: [
        const RestDay(id: 'fri', kind: WeekdayRest(DateTime.friday)),
        const RestDay(
          id: 'sat',
          kind: WeekdayRest(DateTime.saturday),
          scope: RestScope.newOnly,
        ),
      ],
      boundary: Boundary.ayah,
      createdAt: start,
    );
    final log = Log()..imported(start, Quran.all);
    final task = buildDayPlan(plan, log.events, start).taskFor(Track.far)!;
    // Jan 2-11 has one Friday: 604 pages over 9 active days.
    expect((task.info as FarTaskInfo).stepPages, closeTo(604 / 9, 1e-9));
  });

  test('with rest days the cycle still ends on its last active day', () {
    final plan = Plan(
      id: 'p',
      name: 'rest',
      rules: [rotation('r', const FixedCycle(10), createdAt: start)],
      restDays: [const RestDay(id: 'fri', kind: WeekdayRest(DateTime.friday))],
      boundary: Boundary.surah,
      createdAt: start,
    );
    // Juz 30 over Jan 2-11 without Friday Jan 8: 9 active days.
    final log = Log()..imported(start, juz(30));
    final days = log.run(plan, start, 11);
    expect(days[6].restScope, RestScope.all);
    final active = [
      for (final day in days.take(10))
        if (day.restScope == null) day.taskFor(Track.far)!,
    ];
    expect(active, hasLength(9));
    expect(active.last.ranges.last, Quran.ayahCount);
    for (final task in active.take(8)) {
      expect(task.ranges.last, lessThan(Quran.ayahCount));
    }
    expect((days[10].taskFor(Track.far)!.info as FarTaskInfo).cycle, 2);
  });
}
