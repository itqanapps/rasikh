import 'dart:convert';

import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

Plan roundTrip(Plan plan) => Plan.fromJson(
  jsonDecode(jsonEncode(plan.toJson())) as Map<String, Object?>,
);

void main() {
  final created = d('2026-12-19');

  final full = Plan(
    id: 'p1',
    name: 'Mine',
    newTrack: const NewTrack(enabled: true, unit: AmountUnit.pages, value: 2),
    rules: [
      Rule(
        id: 'r1',
        label: 'Daily near',
        selector: const MemDaysSelector(3),
        createdAt: created,
      ),
      Rule(
        id: 'r2',
        selector: const CalDaysSelector(7),
        cadence: const WeekdaysCadence({5, 1}),
        createdAt: created,
      ),
      Rule(id: 'r3', selector: const LastPagesSelector(20), createdAt: created),
      Rule(
        id: 'r4',
        selector: const EstablishedSelector(),
        cadence: const MonthDaysCadence({
          1,
          15,
        }, calendar: CalendarSystem.hijri),
        sizing: const FixedCycle(30),
        createdAt: created,
      ),
      Rule(
        id: 'r5',
        selector: FixedRangeSelector(RangeSet([juz(30), juz(1)])),
        sizing: const FixedAmount(2.5),
        createdAt: created,
      ),
      Rule(
        id: 'r6',
        selector: const AllMemorizedSelector(),
        sizing: const FixedAmount(20),
        createdAt: created,
      ),
    ],
    restDays: [
      const RestDay(id: 'x1', kind: WeekdayRest(5)),
      RestDay(id: 'x2', kind: DateRest(created), scope: RestScope.newOnly),
      RestDay(id: 'x3', kind: DateRangeRest(created, created.addDays(3))),
      const RestDay(
        id: 'x4',
        kind: MonthDayRest(1, calendar: CalendarSystem.hijri),
      ),
      const RestDay(
        id: 'x5',
        kind: HijriAnnualRest(month: 9, fromDay: 1, toDay: 30),
        scope: RestScope.newOnly,
      ),
    ],
    missedPolicy: MissedPolicy.spread,
    boundary: Boundary.hizb,
    createdAt: created,
  );

  test('round-trips every selector, cadence, sizing and rest kind', () {
    expect(roundTrip(full), full);
  });

  test('writes the version and the documented shape', () {
    final json = full.toJson();
    expect(json['version'], 1);
    expect(json['newTrack'], {
      'enabled': true,
      'amount': {'unit': 'pages', 'value': 2},
    });
    expect((json['rules'] as List).first, {
      'id': 'r1',
      'label': 'Daily near',
      'selector': {'type': 'memDays', 'n': 3},
      'cadence': {'type': 'daily'},
      'sizing': null,
      'createdAt': '2026-12-19',
    });
    expect((json['restDays'] as List).first, {
      'id': 'x1',
      'kind': {'type': 'weekday', 'weekday': 5},
      'scope': 'all',
    });
  });

  test('round-trips the new-memorization start point', () {
    final plan = full.copyWith(
      newTrack: const NewTrack(enabled: true, startAt: 5105),
    );
    expect(roundTrip(plan), plan);
    expect(plan.toJson()['newTrack'], {
      'enabled': true,
      'amount': {'unit': 'ayahs', 'value': 5},
      'startAt': 5105,
    });
    expect(
      () => NewTrack.fromJson({
        'enabled': true,
        'amount': {'unit': 'ayahs', 'value': 5},
        'startAt': 7000,
      }),
      throwsFormatException,
    );
  });

  test('round-trips every preset', () {
    for (final preset in PlanPreset.values) {
      final plan = preset.build(id: 'p', name: preset.name, createdAt: created);
      expect(roundTrip(plan), plan, reason: preset.name);
    }
  });

  test('rejects unsupported versions and invalid content', () {
    final json = full.toJson();
    expect(() => Plan.fromJson({...json, 'version': 2}), throwsFormatException);
    expect(
      () => Plan.fromJson({...json, 'boundary': 'line'}),
      throwsFormatException,
    );
    expect(
      () => Plan.fromJson({...json}..remove('name')),
      throwsFormatException,
    );
    final badRule = {
      'id': 'r',
      'selector': {'type': 'established'},
      'cadence': {'type': 'daily'},
      'sizing': null,
      'createdAt': '2026-12-19',
    };
    expect(() => Rule.fromJson(badRule), throwsFormatException);
    expect(
      () => Selector.fromJson({'type': 'memDays', 'n': 0}),
      throwsFormatException,
    );
    expect(
      () => Selector.fromJson({
        'type': 'fixedRange',
        'ranges': [
          [10, 5],
        ],
      }),
      throwsFormatException,
    );
    expect(
      () => Cadence.fromJson({
        'type': 'weekdays',
        'weekdays': [8],
      }),
      throwsFormatException,
    );
    expect(
      () => Sizing.fromJson({'type': 'fixedCycle', 'days': 0}),
      throwsFormatException,
    );
    expect(
      () => RestKind.fromJson({'type': 'weekday', 'weekday': 0}),
      throwsFormatException,
    );
  });
}
