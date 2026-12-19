import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/features/plan/rest_merge.dart';
import 'package:rasikh_core/rasikh_core.dart';

void main() {
  final day1 = LocalDate(2026, 12, 20);
  final day2 = LocalDate(2026, 12, 21);
  final day3 = LocalDate(2026, 12, 22);
  final base = PlanPreset.starter
      .build(id: 'p', name: 's', createdAt: LocalDate(2026, 12, 1))
      .copyWith(
        restDays: [
          const RestDay(id: 'w', kind: WeekdayRest(DateTime.friday)),
          RestDay(id: 'a', kind: DateRest(day1)),
          RestDay(id: 'b', kind: DateRest(day2)),
        ],
      );
  Plan withRests(List<RestDay> rests) => base.copyWith(restDays: rests);
  List<(Object, RestScope)> rests(Plan p) => [
    for (final r in p.restDays) (r.kind, r.scope),
  ];

  test('brings in dates added, rescoped or removed elsewhere', () {
    final active = withRests([
      base.restDays[0],
      RestDay(id: 'a', kind: DateRest(day1), scope: RestScope.newOnly),
      RestDay(id: 'c', kind: DateRest(day3)),
    ]);
    final draft = base.copyWith(missedPolicy: MissedPolicy.skip);
    final merged = mergeDateRests(base: base, active: active, draft: draft);
    expect(merged.missedPolicy, MissedPolicy.skip);
    expect(rests(merged), [
      (const WeekdayRest(DateTime.friday), RestScope.all),
      (DateRest(day1), RestScope.newOnly),
      (DateRest(day3), RestScope.all),
    ]);
  });

  test('dates changed in the draft win; recurring entries untouched', () {
    final active = withRests([
      RestDay(id: 'a', kind: DateRest(day1), scope: RestScope.newOnly),
      base.restDays[2],
    ]);
    final draft = withRests([
      RestDay(id: 'x', kind: DateRest(day2), scope: RestScope.newOnly),
    ]);
    final merged = mergeDateRests(base: base, active: active, draft: draft);
    // day1 was removed in the draft and rescoped elsewhere: stays removed.
    // The weekday removed elsewhere is not merged (recurring).
    expect(rests(merged), [(DateRest(day2), RestScope.newOnly)]);
  });

  test('another active plan leaves the draft as is', () {
    final other = PlanPreset.starter.build(
      id: 'q',
      name: 's',
      createdAt: LocalDate(2026, 12, 1),
    );
    final draft = withRests(const []);
    expect(mergeDateRests(base: base, active: other, draft: draft), draft);
  });
}
