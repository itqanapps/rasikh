import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02');
  final plan = PlanPreset.starter
      .build(id: 'p', name: 's', createdAt: start)
      .copyWith(
        restDays: [
          const RestDay(id: 'fri', kind: WeekdayRest(DateTime.friday)),
        ],
      );

  List<String> describe(List<DayPlan> days) => [
    for (final day in days)
      '${day.date} ${day.restScope} '
          '${[for (final t in day.tasks) '${t.track.name}:${t.ranges}'].join(' ')}',
  ];

  test('matches doing every task day by day', () {
    final base = Log()..imported(start, juz(29, 30));
    final projected = projectDays(plan, base.events, start, 21);

    final simulated = (Log()..imported(start, juz(29, 30))).run(
      plan,
      start,
      21,
    );
    expect(describe(projected), describe(simulated));
    expect(projected, hasLength(21));
    expect(projected[6].restScope, RestScope.all);
  });

  test('does not modify the given events', () {
    final log = Log()..imported(start, juz(30));
    final before = List.of(log.events);
    projectDays(plan, log.events, start, 5);
    expect(log.events, before);
  });

  test('starts from real progress recorded today', () {
    final log = Log()
      ..imported(start, juz(30))
      ..memorized(start, span(1, 1, 1, 7));
    final days = projectDays(plan, log.events, start, 2);
    // Today's suggestion is unchanged; tomorrow follows the real event.
    expect(
      days[0].taskFor(Track.newMemorization)!.ranges,
      RangeSet.single(span(1, 1, 1, 5)),
    );
    expect(
      days[1].taskFor(Track.newMemorization)!.ranges,
      RangeSet.single(span(2, 1, 2, 5)),
    );
  });

  test('a skipped track today is not projected as done', () {
    final log = Log()
      ..imported(start, juz(30))
      ..skipped(start, Track.newMemorization);
    final days = projectDays(plan, log.events, start, 2);
    expect(days[0].taskFor(Track.newMemorization), isNull);
    expect(
      days[1].taskFor(Track.newMemorization)!.ranges,
      RangeSet.single(span(1, 1, 1, 5)),
    );
  });

  test('a free revision from the map does not complete a task', () {
    final day = start.addDays(1);
    final base = Log()
      ..imported(start, juz(30))
      ..memorized(start, span(1, 1, 1, 5));
    final near = projectDays(plan, base.events, day, 1)[0].taskFor(Track.near)!;
    final rotation = plan.rules.firstWhere((r) => r.kind == RuleKind.rotation);
    final far = projectDays(
      plan,
      base.events,
      day,
      1,
    )[0].tasks.firstWhere((t) => t.track == Track.far);

    final fromMap = Log()..revised(day, surah(1), source: RevisionSource.map);
    final manual = Log()..revised(day, surah(1));
    final withRule = Log()
      ..revised(day, surah(1), ruleId: rotation.id, source: RevisionSource.map);
    expect(near.isProgress(fromMap.events.single), isFalse);
    expect(far.isProgress(withRule.events.single), isFalse);
    expect(near.isProgress(manual.events.single), isTrue);
  });
}
