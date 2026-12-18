import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday

  Plan planWith(List<Rule> rules) =>
      Plan(id: 'p', name: 'near', rules: rules, createdAt: start);

  Task? nearTask(Plan plan, Log log, LocalDate date) =>
      buildDayPlan(plan, log.events, date).taskFor(Track.near);

  group('memDays', () {
    final plan = planWith([
      near('n', const MemDaysSelector(2), createdAt: start),
    ]);

    test('counts memorization days, not calendar days', () {
      final log = Log()
        ..memorized(start, span(2, 1, 2, 5))
        ..memorized(start.addDays(3), span(2, 6, 2, 10))
        ..memorized(start.addDays(3), span(2, 11, 2, 12))
        ..memorized(start.addDays(9), span(2, 13, 2, 20));
      expect(
        nearTask(plan, log, start.addDays(20))!.ranges,
        RangeSet.single(span(2, 6, 2, 20)),
      );
    });

    test('excludes today and needs history', () {
      final log = Log()..memorized(start, span(2, 1, 2, 5));
      expect(nearTask(plan, log, start), isNull);
      expect(
        nearTask(plan, log, start.addDays(1))!.ranges,
        RangeSet.single(span(2, 1, 2, 5)),
      );
    });
  });

  test('calDays selects [D-n, D-1]', () {
    final plan = planWith([
      near('n', const CalDaysSelector(3), createdAt: start),
    ]);
    final log = Log()
      ..memorized(start, span(2, 1, 2, 5))
      ..memorized(start.addDays(1), span(2, 6, 2, 10))
      ..memorized(start.addDays(3), span(2, 11, 2, 15))
      ..memorized(start.addDays(4), span(2, 16, 2, 20));
    expect(
      nearTask(plan, log, start.addDays(4))!.ranges,
      RangeSet.single(span(2, 6, 2, 15)),
    );
  });

  test('lastPages accumulates whole events until n pages', () {
    final plan = planWith([
      near('n', const LastPagesSelector(2), createdAt: start),
    ]);
    final log = Log()
      ..memorized(start, pages(10))
      ..memorized(start.addDays(1), pages(11))
      ..memorized(start.addDays(2), span(2, 77, 2, 80)) // part of page 12
      ..memorized(start.addDays(3), pages(13));
    // Page 13 (1) + part of page 12 (<1) + page 11 reaches 2 pages.
    expect(
      nearTask(plan, log, start.addDays(4))!.ranges,
      RangeSet([pages(11), span(2, 77, 2, 80), pages(13)]),
    );
  });

  test('active near rules merge into one task with all rule ids', () {
    final plan = planWith([
      near('daily', const MemDaysSelector(1), createdAt: start),
      near(
        'friday',
        const CalDaysSelector(7),
        cadence: const WeekdaysCadence({DateTime.friday}),
        createdAt: start,
      ),
    ]);
    final log = Log();
    for (var i = 0; i < 6; i++) {
      log.memorized(start.addDays(i), pages(10 + i));
    }
    final thursday = start.addDays(5);
    final friday = start.addDays(6);
    final onThursday = nearTask(plan, log, thursday)!;
    expect(onThursday.ruleIds, ['daily']);
    expect(onThursday.ranges, RangeSet.single(pages(14)));
    final onFriday = nearTask(plan, log, friday)!;
    expect(onFriday.ruleIds, ['daily', 'friday']);
    expect(onFriday.ranges, RangeSet.single(pages(10, 15)));
  });

  test('only material still memorized is revised', () {
    final plan = planWith([
      near('n', const MemDaysSelector(3), createdAt: start),
    ]);
    final log = Log()
      ..memorized(start, span(2, 1, 2, 20))
      ..unmarked(start.addDays(1), span(2, 6, 2, 10));
    expect(
      nearTask(plan, log, start.addDays(1))!.ranges,
      RangeSet([span(2, 1, 2, 5), span(2, 11, 2, 20)]),
    );
  });

  test('skipping the near track or one rule', () {
    final plan = planWith([
      near('a', const MemDaysSelector(1), createdAt: start),
      near('b', const CalDaysSelector(7), createdAt: start),
    ]);
    final log = Log()
      ..memorized(start, span(2, 1, 2, 5))
      ..memorized(start.addDays(1), span(2, 6, 2, 10))
      ..skipped(start.addDays(2), Track.near, ruleId: 'a')
      ..skipped(start.addDays(3), Track.near);
    final partial = nearTask(plan, log, start.addDays(2))!;
    expect(partial.ruleIds, ['b']);
    expect(partial.ranges, RangeSet.single(span(2, 1, 2, 10)));
    expect(nearTask(plan, log, start.addDays(3)), isNull);
  });

  test('a rule is not in effect before its creation date', () {
    final plan = planWith([
      near('n', const MemDaysSelector(1), createdAt: start.addDays(5)),
    ]);
    final log = Log()..memorized(start, span(2, 1, 2, 5));
    expect(nearTask(plan, log, start.addDays(1)), isNull);
    expect(nearTask(plan, log, start.addDays(5)), isNotNull);
  });
}
