import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/today/today_view.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../helpers/app.dart';
import 'today_fixture.dart';

void main() {
  final plan = PlanPreset.starter.build(
    id: 'p',
    name: 'starter',
    createdAt: LocalDate(2026, 12, 10),
  );
  final t = DateTime.utc(2026, 12, 10);
  final yesterday = testToday.addDays(-1);

  TodayView view(List<Event> events, {Plan? withPlan}) =>
      TodayView(today: testToday, plan: withPlan ?? plan, events: events);

  test('past days mark what was done, by track', () {
    final v = view([
      Memorized(
        id: 'm',
        date: yesterday,
        createdAt: t,
        range: span(1, 1, 1, 7),
      ),
      Revised(id: 'r', date: yesterday, createdAt: t, range: span(1, 1, 1, 7)),
      Revised(
        id: 'f',
        date: yesterday,
        createdAt: t,
        range: span(78, 1, 78, 40),
        ruleId: 'p.rotation',
      ),
    ]);
    expect(v.marks(yesterday), const [
      DayMark(Track.newMemorization, done: true),
      DayMark(Track.near, done: true),
      DayMark(Track.far, done: true),
    ]);
    expect(v.marks(testToday.addDays(-3)), isEmpty);
  });

  test('today marks fill in as tasks are done; future days are planned', () {
    final v = view([
      Memorized(
        id: 'm',
        date: testToday,
        createdAt: t,
        range: span(1, 1, 1, 5),
      ),
    ]);
    expect(v.marks(testToday), const [
      DayMark(Track.newMemorization, done: true),
    ]);
    expect(v.tasks.single.done, isTrue);
    expect(
      v.marks(testToday.addDays(1)),
      contains(const DayMark(Track.newMemorization, done: false)),
    );
    expect(v.projected(testToday.addDays(30)), isNull);
  });

  test('rest days come from the plan, one-off rest included', () {
    final v = view(
      const [],
      withPlan: plan.copyWith(
        restDays: [RestDay(id: 'r', kind: DateRest(testToday.addDays(2)))],
      ),
    );
    expect(v.restScope(testToday.addDays(2)), RestScope.all);
    expect(v.dateRestOn(testToday.addDays(2)), isNotNull);
    expect(v.marks(testToday.addDays(2)), isEmpty);
    expect(v.restScope(testToday), isNull);
  });

  test('without a plan there is nothing to plan', () {
    final v = TodayView(today: testToday, plan: null, events: const []);
    expect(v.dayPlan, isNull);
    expect(v.tasks, isEmpty);
    expect(v.allDone, isFalse);
  });

  test('a revision from the map completes no task and marks no track', () {
    final memorized = Memorized(
      id: 'm',
      date: yesterday,
      createdAt: t,
      range: span(1, 1, 1, 7),
    );
    Revised revised(LocalDate date, RevisionSource source) => Revised(
      id: 'r${date.toIso()}',
      date: date,
      createdAt: t,
      range: span(1, 1, 1, 7),
      source: source,
    );

    final fromMap = view([
      memorized,
      revised(testToday, RevisionSource.map),
      revised(yesterday, RevisionSource.map),
    ]);
    final near = fromMap.tasks.firstWhere((t) => t.task.track == Track.near);
    expect(near.done, isFalse);
    expect(fromMap.marks(yesterday), const [
      DayMark(Track.newMemorization, done: true),
    ]);

    // A manual log (or the task's own action) still counts.
    final manual = view([memorized, revised(testToday, RevisionSource.task)]);
    expect(
      manual.tasks.firstWhere((t) => t.task.track == Track.near).done,
      isTrue,
    );
  });

  test('progress recorded on a rest day keeps it a rest day', () {
    final memorized = Memorized(
      id: 'm',
      date: yesterday,
      createdAt: t,
      range: span(1, 1, 1, 7),
    );
    final rest = plan.copyWith(
      restDays: [RestDay(id: 'r', kind: DateRest(testToday))],
    );
    final before = view([memorized], withPlan: rest);
    final v = view([
      memorized,
      Revised(id: 'r', date: testToday, createdAt: t, range: span(1, 1, 1, 7)),
      Memorized(
        id: 'm2',
        date: testToday,
        createdAt: t,
        range: span(2, 1, 2, 5),
      ),
    ], withPlan: rest);

    expect(v.restScope(testToday), RestScope.all);
    expect(v.tasks, isEmpty);
    expect(v.progressOn(testToday).map((e) => e.id), ['r', 'm2']);
    expect(v.recordedMarks(testToday), const [
      DayMark(Track.newMemorization, done: true),
      DayMark(Track.near, done: true),
    ]);

    // Tomorrow is next; new memorization continues after what was recorded.
    expect(before.nextUp!.date, testToday.addDays(1));
    expect(v.nextUp!.date, testToday.addDays(1));
    expect(
      before.nextUp!.taskFor(Track.newMemorization)!.ranges.first,
      span(2, 1, 2, 1).start,
    );
    expect(
      v.nextUp!.taskFor(Track.newMemorization)!.ranges.first,
      span(2, 6, 2, 6).start,
    );
  });

  test('next up skips rest days and is null when nothing is ahead', () {
    final weekend = plan.copyWith(
      restDays: [
        const RestDay(id: 'a', kind: WeekdayRest(DateTime.saturday)),
        const RestDay(id: 'b', kind: WeekdayRest(DateTime.sunday)),
      ],
    );
    expect(
      view(const [], withPlan: weekend).nextUp!.date,
      testToday.addDays(2),
    );

    final always = plan.copyWith(
      restDays: [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          RestDay(id: 'r$d', kind: WeekdayRest(d)),
      ],
    );
    expect(view(const [], withPlan: always).nextUp, isNull);
  });
}
