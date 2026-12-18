import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final created = d('2026-12-19');

  group('Rule', () {
    test('kind follows the selector', () {
      expect(
        near('n', const MemDaysSelector(3), createdAt: created).kind,
        RuleKind.near,
      );
      expect(
        rotation('r', const FixedCycle(30), createdAt: created).kind,
        RuleKind.rotation,
      );
    });

    test('sizing is required for rotations only', () {
      expect(
        () => Rule(
          id: 'r',
          selector: const EstablishedSelector(),
          createdAt: created,
        ),
        throwsArgumentError,
      );
      expect(
        () => Rule(
          id: 'n',
          selector: const MemDaysSelector(3),
          sizing: const FixedCycle(7),
          createdAt: created,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Cadence', () {
    CalendarDay day(String iso, {int offset = 0}) =>
        CalendarDay(d(iso), hijriOffset: offset);

    test('daily and weekdays', () {
      expect(const DailyCadence().matches(day('2026-12-19')), isTrue);
      const fridays = WeekdaysCadence({DateTime.friday});
      expect(fridays.matches(day('2026-12-18')), isTrue);
      expect(fridays.matches(day('2026-12-19')), isFalse);
    });

    test('Gregorian month days skip months without the day', () {
      const cadence = MonthDaysCadence({1, 31});
      expect(cadence.matches(day('2026-12-01')), isTrue);
      expect(cadence.matches(day('2026-12-31')), isTrue);
      expect(cadence.matches(day('2026-11-30')), isFalse);
      expect(cadence.matches(day('2026-12-02')), isFalse);
    });

    test('Hijri month days honour the offset', () {
      const cadence = MonthDaysCadence({1}, calendar: CalendarSystem.hijri);
      expect(cadence.matches(day('2026-02-18')), isTrue);
      expect(cadence.matches(day('2026-02-17')), isFalse);
      expect(cadence.matches(day('2026-02-17', offset: 1)), isTrue);
    });
  });

  group('RestKind', () {
    CalendarDay day(String iso) => CalendarDay(d(iso));

    test('weekday, date and date range', () {
      expect(const WeekdayRest(5).matches(day('2026-12-18')), isTrue);
      expect(DateRest(d('2026-12-19')).matches(day('2026-12-19')), isTrue);
      final range = DateRangeRest(d('2026-12-20'), d('2026-12-22'));
      expect(range.matches(day('2026-12-19')), isFalse);
      expect(range.matches(day('2026-12-20')), isTrue);
      expect(range.matches(day('2026-12-22')), isTrue);
      expect(range.matches(day('2026-12-23')), isFalse);
    });

    test('month day in both calendars', () {
      expect(const MonthDayRest(15).matches(day('2026-12-15')), isTrue);
      const hijri = MonthDayRest(1, calendar: CalendarSystem.hijri);
      expect(hijri.matches(day('2026-03-20')), isTrue);
      expect(hijri.matches(day('2026-03-21')), isFalse);
    });

    test('Hijri annual covers Ramadan of every year', () {
      const ramadan = HijriAnnualRest(month: 9, fromDay: 1, toDay: 30);
      expect(ramadan.matches(day('2026-02-17')), isFalse);
      expect(ramadan.matches(day('2026-02-18')), isTrue);
      expect(ramadan.matches(day('2026-03-19')), isTrue);
      expect(ramadan.matches(day('2026-03-20')), isFalse);
      expect(ramadan.matches(day('2027-02-08')), isTrue);
      expect(ramadan.matches(day('2027-03-09')), isFalse);
    });
  });

  group('presets', () {
    test('match the documented rules', () {
      final starter = PlanPreset.starter.build(
        id: 'p',
        name: 'Starter',
        createdAt: created,
      );
      expect(starter.newTrack.value, 5);
      expect(starter.newTrack.unit, AmountUnit.ayahs);
      expect(
        [for (final r in starter.rules) r.selector],
        [
          const MemDaysSelector(3),
          const CalDaysSelector(7),
          const EstablishedSelector(),
        ],
      );
      expect(starter.rules[1].cadence, const WeekdaysCadence({5}));
      expect(starter.rules[2].sizing, const FixedCycle(30));
      expect(
        [for (final r in starter.rules) r.id],
        ['p.near', 'p.weekly', 'p.rotation'],
      );

      final sabaq = PlanPreset.sabaqSabqiManzil.build(
        id: 'p',
        name: 'S',
        createdAt: created,
      );
      expect(sabaq.newTrack.unit, AmountUnit.pages);
      expect(sabaq.newTrack.value, 1);
      expect(sabaq.rules.first.selector, const LastPagesSelector(20));
      expect(sabaq.rules.last.sizing, const FixedAmount(20));

      final weekly = PlanPreset.weeklyKhatm.build(
        id: 'p',
        name: 'W',
        createdAt: created,
      );
      expect(weekly.newTrack.enabled, isFalse);
      expect(weekly.rules.single.selector, const AllMemorizedSelector());
      expect(weekly.rules.single.sizing, const FixedCycle(7));

      final monthly = PlanPreset.monthlyKhatm.build(
        id: 'p',
        name: 'M',
        createdAt: created,
      );
      expect(monthly.rules.single.sizing, const FixedCycle(30));

      final custom = PlanPreset.custom.build(
        id: 'p',
        name: 'C',
        createdAt: created,
      );
      expect(custom.rules, isEmpty);
      expect(custom.newTrack.enabled, isFalse);

      for (final p in [starter, sabaq, weekly, monthly, custom]) {
        expect(p.missedPolicy, MissedPolicy.shift);
        expect(p.boundary, Boundary.surah);
        expect(p.restDays, isEmpty);
      }
    });
  });
}
