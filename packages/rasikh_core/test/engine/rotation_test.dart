import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02'); // Saturday

  Plan planWith(
    List<Rule> rules, {
    MissedPolicy policy = MissedPolicy.shift,
    Boundary boundary = Boundary.page,
    List<RestDay> restDays = const [],
  }) => Plan(
    id: 'p',
    name: 'rotation',
    rules: rules,
    missedPolicy: policy,
    boundary: boundary,
    restDays: restDays,
    createdAt: start,
  );

  FarTaskInfo infoOf(Task task) => task.info as FarTaskInfo;

  group('pointer and cycles', () {
    // Juz 30 is pages 582-604 (23 pages); 10-day cycle = 3 pages a day.
    final plan = planWith([
      rotation('r', const FixedCycle(10), createdAt: start),
    ]);

    test('walks the pool in order and ends exactly on day 10', () {
      final log = Log()..imported(start, juz(30));
      final days = log.run(plan, start, 12);
      final ranges = [for (final day in days) farTask(day)!.ranges];
      // step = 23 / 10 = 2.3 pages; targets 2.3, 4.6, 6.9 snap to page ends.
      expect(ranges[0], RangeSet.single(pages(582, 583)));
      expect(ranges[1], RangeSet.single(pages(584, 586)));
      expect(ranges[2], RangeSet.single(pages(587, 588)));
      expect(ranges[8], RangeSet.single(pages(600, 602)));
      expect(ranges[9], RangeSet.single(pages(603, 604)));
      expect(ranges[10], RangeSet.single(pages(582, 583)));

      final first = infoOf(farTask(days[0])!);
      expect(first.cycle, 1);
      expect(first.cycleDay, 1);
      expect(first.cycleLength, 10);
      expect(first.stepPages, closeTo(2.3, 1e-9));
      expect(first.targetPages, closeTo(2.3, 1e-9));
      expect(first.poolPages, closeTo(23, 1e-9));
      final second = infoOf(farTask(days[10])!);
      expect(second.cycle, 2);
      expect(second.cycleStart, start.addDays(10));
      expect(infoOf(farTask(days[11])!).cycleDay, 2);
    });

    test('end positions stay within half a page of k x step', () {
      final log = Log()..imported(start, juz(30));
      final days = log.run(plan, start, 10);
      var end = 0.0;
      for (var k = 1; k <= 10; k++) {
        end += farTask(days[k - 1])!.pages;
        expect(end, closeTo(k * 2.3, 0.5 + 1e-9), reason: 'day $k');
      }
      expect(end, closeTo(23, 1e-9));
    });

    test('continues after what was actually revised', () {
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 590), ruleId: 'r');
      // Ahead of the day-2 target (4.6): one step further, to 11.3.
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(1)))!;
      expect(task.ranges, RangeSet.single(pages(591, 592)));
    });

    test('free revision and other rules do not move the pointer', () {
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 590))
        ..revised(start, pages(582, 590), ruleId: 'other');
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(1)))!;
      expect(task.ranges, RangeSet.single(pages(582, 583)));
    });

    test('pointer outside the pool moves to the next pool position', () {
      final log = Log()
        ..imported(start, surah(1))
        ..imported(start, juz(30))
        ..revised(start, surah(1), ruleId: 'r')
        ..revised(start, span(2, 1, 2, 5), ruleId: 'r');
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(1)))!;
      expect(task.ranges.first, juz(30).start);
    });

    test('crosses gaps in the pool', () {
      final log = Log()
        ..imported(start, surah(1))
        ..imported(start, juz(30));
      final amountPlan = planWith([
        rotation('r', const FixedAmount(2), createdAt: start),
      ], boundary: Boundary.ayah);
      final task = farTask(buildDayPlan(amountPlan, log.events, start))!;
      expect(task.ranges, RangeSet([surah(1), pages(582)]));
      expect(task.pages, closeTo(2, 1e-9));
    });

    test('a revision that goes back starts a new cycle', () {
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 600), ruleId: 'r')
        ..revised(start.addDays(1), pages(582, 584), ruleId: 'r');
      final info = infoOf(
        farTask(buildDayPlan(plan, log.events, start.addDays(2)))!,
      );
      expect(info.cycle, 2);
      expect(info.cycleStart, start.addDays(1));
      expect(info.cycleDay, 2);
    });
  });

  group('pools', () {
    test('fixed range is limited to memorized material', () {
      final plan = planWith([
        rotation(
          'r',
          const FixedAmount(50),
          selector: FixedRangeSelector(RangeSet([juz(29, 30)])),
          createdAt: start,
        ),
      ]);
      final log = Log()
        ..imported(start, juz(1))
        ..imported(start, surah(67))
        ..imported(start, surah(78));
      final task = farTask(buildDayPlan(plan, log.events, start))!;
      expect(task.ranges, RangeSet([surah(67), surah(78)]));
    });

    test('established excludes consolidating material', () {
      final plan = planWith([
        near('n', const MemDaysSelector(3), createdAt: start),
        rotation(
          'r',
          const FixedAmount(50),
          selector: const EstablishedSelector(),
          createdAt: start,
        ),
      ]);
      final log = Log()
        ..imported(start, juz(30))
        ..memorized(start, surah(67));
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(1)))!;
      expect(task.ranges, RangeSet.single(juz(30)));
    });

    test('no task for an empty pool', () {
      final plan = planWith([
        rotation('r', const FixedCycle(7), createdAt: start),
      ]);
      expect(buildDayPlan(plan, const [], start).tasks, isEmpty);
    });

    test('no task before the rule is created', () {
      final plan = planWith([
        rotation('r', const FixedCycle(7), createdAt: start.addDays(2)),
      ]);
      final log = Log()..imported(start, juz(30));
      expect(farTask(buildDayPlan(plan, log.events, start.addDays(1))), isNull);
      expect(
        farTask(buildDayPlan(plan, log.events, start.addDays(2))),
        isNotNull,
      );
    });
  });

  group('sizing', () {
    test('fixed amount computes the cycle length from the cadence', () {
      final log = Log()..imported(start, juz(30));
      final daily = planWith([
        rotation('r', const FixedAmount(5), createdAt: start),
      ]);
      expect(
        infoOf(farTask(buildDayPlan(daily, log.events, start))!).cycleLength,
        5,
      );
      final weekdays = planWith([
        rotation(
          'r',
          const FixedAmount(5),
          cadence: const WeekdaysCadence({1, 2, 3, 4, 5}),
          createdAt: start.addDays(2),
        ),
      ]);
      // Five active days Monday..Friday.
      final monday = start.addDays(2);
      final info = infoOf(farTask(buildDayPlan(weekdays, log.events, monday))!);
      expect(info.cycleLength, 5);
      expect(info.cycleStart, monday);
    });

    test('fixed cycle spreads the pool over active days only', () {
      final plan = planWith(
        [rotation('r', const FixedCycle(7), createdAt: start)],
        restDays: [
          const RestDay(id: 'fri', kind: WeekdayRest(DateTime.friday)),
        ],
        boundary: Boundary.ayah,
      );
      final log = Log()..imported(start, Quran.all);
      // 604 pages over 6 active days.
      expect(
        infoOf(farTask(buildDayPlan(plan, log.events, start))!).stepPages,
        closeTo(604 / 6, 1e-9),
      );
    });

    test('a first cycle that elapsed before any revision starts today', () {
      final created = start.addDays(-40);
      final plan = planWith([
        rotation(
          'r',
          const FixedCycle(30),
          selector: const EstablishedSelector(),
          createdAt: created,
        ),
      ]);
      final log = Log()..imported(start, juz(30));
      final info = infoOf(farTask(buildDayPlan(plan, log.events, start))!);
      expect(info.cycle, 1);
      expect(info.cycleStart, start);
      expect(info.cycleDay, 1);
    });

    test('a first cycle in progress starts at the rule creation', () {
      final created = start.addDays(-3);
      final plan = planWith([
        rotation('r', const FixedCycle(30), createdAt: created),
      ]);
      final log = Log()..imported(start, juz(30));
      final info = infoOf(farTask(buildDayPlan(plan, log.events, start))!);
      expect(info.cycleStart, created);
      expect(info.cycleDay, 4);
    });
  });

  group('weak imports first', () {
    final plan = planWith([
      rotation(
        'r',
        const FixedAmount(10),
        selector: const EstablishedSelector(),
        createdAt: start,
      ),
    ]);

    test('weak material leads the first cycle, then the regular order', () {
      final log = Log()
        ..imported(start, juz(1)) // pages 1-21
        ..imported(start, juz(30), strength: Strength.weak); // pages 582-604
      final days = log.run(plan, start, 6);
      expect(farTask(days[0])!.ranges, RangeSet.single(pages(582, 591)));
      expect(farTask(days[1])!.ranges, RangeSet.single(pages(592, 601)));
      // The last 3 weak pages, then juz 1 from its start.
      expect(
        farTask(days[2])!.ranges,
        RangeSet([pages(1, 7), pages(602, 604)]),
      );
      expect(farTask(days[3])!.ranges, RangeSet.single(pages(8, 17)));
      // End of the first cycle: the rest of juz 1 only.
      expect(farTask(days[4])!.ranges, RangeSet.single(pages(18, 21)));
      // Second cycle: plain mushaf order over the whole pool.
      expect(farTask(days[5])!.ranges, RangeSet.single(pages(1, 10)));
      expect(infoOf(farTask(days[5])!).cycle, 2);
    });

    test('weak material revised before does not lead', () {
      final log = Log()
        ..imported(start, juz(1))
        ..imported(start, juz(30), strength: Strength.weak)
        ..revised(start, juz(30));
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(1)))!;
      expect(task.ranges, RangeSet.single(pages(1, 10)));
    });

    test('a later weak mark keeps the cycle order and nothing is skipped', () {
      final log = Log()
        ..imported(start, juz(1)) // pages 1-21
        ..imported(start, juz(30)); // pages 582-604
      log.run(plan, start, 2); // pages 1-10, 11-20
      // "Needs revision" on juz 30 mid-cycle.
      log.imported(start.addDays(2), juz(30), strength: Strength.weak);
      final days = log.run(plan, start.addDays(2), 3);
      expect(farTask(days[0])!.ranges, RangeSet([pages(21), pages(582, 590)]));
      expect(farTask(days[1])!.ranges, RangeSet.single(pages(591, 600)));
      expect(farTask(days[2])!.ranges, RangeSet.single(pages(601, 604)));
      expect(infoOf(farTask(days[2])!).cycle, 1);
    });
  });

  group('missed days', () {
    // Juz 30, 10-day cycle, 3 pages a day. Days 3-5 (Jan 4-6) are missed.
    bool missJan4to6(LocalDate date, Task task) {
      final n = date.difference(start);
      return n < 2 || n > 4;
    }

    List<DayPlan> runWith(MissedPolicy policy) {
      final plan = planWith([
        rotation('r', const FixedCycle(10), createdAt: start),
      ], policy: policy);
      final log = Log()..imported(start, juz(30));
      return log.run(plan, start, 14, doTask: missJan4to6);
    }

    test('shift: k counts revision days, so the cycle runs later', () {
      final days = runWith(MissedPolicy.shift);
      // Day 3 target: k = 3, 6.9 pages, snapped to 7.
      for (var i = 2; i <= 5; i++) {
        expect(farTask(days[i])!.ranges, RangeSet.single(pages(587, 588)));
      }
      expect(infoOf(farTask(days[5])!).missedDays, 3);
      // k = 4: 9.2 pages, snapped to 9.
      expect(farTask(days[6])!.ranges, RangeSet.single(pages(589, 590)));
      expect(infoOf(farTask(days[6])!).missedDays, 0);
      // The 10th revision day ends the cycle exactly, three days late.
      expect(farTask(days[12])!.ranges, RangeSet.single(pages(603, 604)));
      expect(infoOf(farTask(days[13])!).cycle, 2);
    });

    test('spread re-divides what is left over the remaining active days', () {
      final days = runWith(MissedPolicy.spread);
      // Jan 7: pointer 4, (23 - 4) / 5 active days left = 3.8 -> 7.8.
      final jan7 = farTask(days[5])!;
      expect(infoOf(jan7).targetPages, closeTo(3.8, 1e-9));
      expect(jan7.ranges, RangeSet.single(pages(586, 589)));
      expect(farTask(days[6])!.ranges, RangeSet.single(pages(590, 593)));
      // Finishes exactly on the cycle's last day (Jan 11).
      expect(farTask(days[9])!.ranges.last, Quran.ayahCount);
      expect(infoOf(farTask(days[10])!).cycle, 2);
      expect(infoOf(farTask(days[10])!).cycleStart, start.addDays(10));
    });

    test('spread after the cycle end behaves like shift', () {
      final plan = planWith([
        rotation('r', const FixedCycle(5), createdAt: start),
      ], policy: MissedPolicy.spread);
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 586), ruleId: 'r');
      // k = 2, step 4.6: target 9.2, snapped to 9.
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(9)))!;
      expect(infoOf(task).targetPages, closeTo(4.2, 1e-9));
      expect(task.ranges, RangeSet.single(pages(587, 590)));
    });

    test('skip: starts at the snapped (k-1) x step and aims at k x step', () {
      final days = runWith(MissedPolicy.skip);
      expect(farTask(days[2])!.ranges, RangeSet.single(pages(587, 588)));
      // Jan 5: k = 4, start at 6.9 snapped to 7, target 9.2.
      expect(farTask(days[3])!.ranges, RangeSet.single(pages(589, 590)));
      // Jan 7: k = 6, start at 11.5 snapped to 12 (tie: later), target 13.8.
      expect(farTask(days[5])!.ranges, RangeSet.single(pages(594, 595)));
      expect(infoOf(farTask(days[5])!).missedDays, 3);
      expect(farTask(days[6])!.ranges, RangeSet.single(pages(596, 597)));
      // Still ends exactly on the last active day.
      expect(farTask(days[9])!.ranges, RangeSet.single(pages(603, 604)));
    });

    test('skip: a cycle whose window passed starts over today', () {
      final plan = planWith([
        rotation('r', const FixedCycle(10), createdAt: start),
      ], policy: MissedPolicy.skip);
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 590), ruleId: 'r');
      final day = start.addDays(12);
      final task = farTask(buildDayPlan(plan, log.events, day))!;
      expect(infoOf(task).cycle, 2);
      expect(infoOf(task).cycleStart, day);
      expect(task.ranges, RangeSet.single(pages(582, 583)));
    });

    test('a skipped far task counts as missed', () {
      final plan = planWith([
        rotation('r', const FixedCycle(10), createdAt: start),
      ], policy: MissedPolicy.skip);
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 584), ruleId: 'r')
        ..skipped(start.addDays(1), Track.far, ruleId: 'r');
      expect(farTask(buildDayPlan(plan, log.events, start.addDays(1))), isNull);
      // k = 3: start at 4.6 snapped to 5, target 6.9 snapped to 7.
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(2)))!;
      expect(infoOf(task).missedDays, 1);
      expect(task.ranges, RangeSet.single(pages(587, 588)));
    });

    test('days the rule is not active are not missed', () {
      final plan = planWith([
        rotation(
          'r',
          const FixedCycle(14),
          cadence: const WeekdaysCadence({DateTime.saturday}),
          createdAt: start,
        ),
      ], policy: MissedPolicy.skip);
      final log = Log()
        ..imported(start, juz(30))
        ..revised(start, pages(582, 593), ruleId: 'r');
      final task = farTask(buildDayPlan(plan, log.events, start.addDays(7)))!;
      expect(infoOf(task).missedDays, 0);
      expect(task.ranges.first, pages(594).start);
    });

    test('skip without any revision jumps to the share due today', () {
      final plan = planWith([
        rotation('r', const FixedCycle(30), createdAt: start.addDays(-10)),
      ], policy: MissedPolicy.skip);
      final log = Log()..imported(start.addDays(-10), juz(30));
      final task = farTask(buildDayPlan(plan, log.events, start))!;
      expect(infoOf(task).missedDays, 10);
      // k = 11, step 23 / 30: starts near 7.67 pages, the end of page 589.
      expect(task.ranges.first, pages(590).start);
    });
  });
}
