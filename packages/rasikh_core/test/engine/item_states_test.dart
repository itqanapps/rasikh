import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final start = d('2027-01-02');
  final plan = Plan(
    id: 'p',
    name: 'states',
    rules: [
      near('n', const MemDaysSelector(2), createdAt: start),
      rotation(
        'r',
        const FixedCycle(20),
        selector: const EstablishedSelector(),
        createdAt: start,
      ),
    ],
    createdAt: start,
  );

  ItemState stateAt(Log log, LocalDate date, int ayah, {Plan? using}) =>
      deriveStates(using ?? plan, log.events, date).stateOf(ayah);

  test('not memorized is notStarted', () {
    expect(stateAt(Log(), start, 1), ItemState.notStarted);
    final log = Log()
      ..imported(start, surah(1))
      ..unmarked(start.addDays(1), surah(1));
    expect(stateAt(log, start.addDays(1), 1), ItemState.notStarted);
  });

  test('memorized and never revised is consolidating', () {
    final log = Log()..memorized(start, surah(1));
    expect(stateAt(log, start, 1), ItemState.consolidating);
    expect(stateAt(log, start.addDays(60), 1), ItemState.consolidating);
  });

  test('revised but still in a near window is consolidating', () {
    final log = Log()
      ..memorized(start, surah(1))
      ..revised(start.addDays(1), surah(1));
    expect(stateAt(log, start.addDays(1), 1), ItemState.consolidating);
  });

  test('out of every near window and revised is established', () {
    final log = Log()
      ..memorized(start, surah(1))
      ..revised(start.addDays(1), surah(1))
      ..memorized(start.addDays(1), span(2, 1, 2, 5))
      ..memorized(start.addDays(2), span(2, 6, 2, 10));
    // On day 3 the last two memorization days are days 1 and 2.
    expect(stateAt(log, start.addDays(3), 1), ItemState.established);
    expect(stateAt(log, start.addDays(3), idx(2, 1)), ItemState.consolidating);
  });

  test('a near window ignores cadence', () {
    final fridayOnly = Plan(
      id: 'p',
      name: 'f',
      rules: [
        near(
          'n',
          const CalDaysSelector(7),
          cadence: const WeekdaysCadence({DateTime.friday}),
          createdAt: start,
        ),
      ],
      createdAt: start,
    );
    final log = Log()
      ..memorized(start, surah(1))
      ..revised(start.addDays(1), surah(1));
    expect(
      stateAt(log, start.addDays(2), 1, using: fridayOnly),
      ItemState.consolidating,
    );
    expect(
      stateAt(log, start.addDays(8), 1, using: fridayOnly),
      ItemState.established,
    );
  });

  test('due after the rotation cycle length without revision', () {
    final log = Log()..imported(start, juz(30));
    final a = juz(30).start;
    expect(stateAt(log, start, a), ItemState.established);
    expect(stateAt(log, start.addDays(20), a), ItemState.established);
    expect(stateAt(log, start.addDays(21), a), ItemState.due);
    log.revised(start.addDays(21), pages(582));
    expect(stateAt(log, start.addDays(21), a), ItemState.established);
    expect(stateAt(log, start.addDays(21), pages(583).start), ItemState.due);
  });

  test('30 days without any rotation rule', () {
    final nearOnly = Plan(id: 'p', name: 'n', createdAt: start);
    final log = Log()..imported(start, surah(1));
    expect(
      stateAt(log, start.addDays(30), 1, using: nearOnly),
      ItemState.established,
    );
    expect(stateAt(log, start.addDays(31), 1, using: nearOnly), ItemState.due);
  });

  test('the shortest covering rotation decides', () {
    final twoRotations = Plan(
      id: 'p',
      name: 'two',
      rules: [
        rotation('all', const FixedCycle(30), createdAt: start),
        rotation(
          'short',
          const FixedCycle(7),
          selector: FixedRangeSelector(RangeSet.single(surah(1))),
          createdAt: start,
        ),
      ],
      createdAt: start,
    );
    final log = Log()
      ..imported(start, surah(1))
      ..imported(start, surah(2));
    final states = deriveStates(twoRotations, log.events, start.addDays(8));
    expect(states.stateOf(1), ItemState.due);
    expect(states.stateOf(idx(2, 1)), ItemState.established);
  });

  test('fixed amount rotations use their computed cycle length', () {
    final amount = Plan(
      id: 'p',
      name: 'a',
      rules: [rotation('r', const FixedAmount(5), createdAt: start)],
      createdAt: start,
    );
    // 23 pages at 5 a day: 5-day cycle.
    final log = Log()..imported(start, juz(30));
    expect(
      stateAt(log, start.addDays(5), juz(30).start, using: amount),
      ItemState.established,
    );
    expect(
      stateAt(log, start.addDays(6), juz(30).start, using: amount),
      ItemState.due,
    );
  });

  test('weak imports are due until revised', () {
    final log = Log()..imported(start, surah(1), strength: Strength.weak);
    expect(stateAt(log, start, 1), ItemState.due);
    log.revised(start.addDays(1), surah(1));
    expect(stateAt(log, start.addDays(1), 1), ItemState.established);
  });

  test('a weak mark makes established material due until revised', () {
    final log = Log()..imported(start, surah(1));
    expect(stateAt(log, start.addDays(1), 1), ItemState.established);
    log.imported(start.addDays(2), surah(1), strength: Strength.weak);
    expect(stateAt(log, start.addDays(1), 1), ItemState.established);
    expect(stateAt(log, start.addDays(2), 1), ItemState.due);
    log.revised(start.addDays(3), surah(1), source: RevisionSource.map);
    expect(stateAt(log, start.addDays(3), 1), ItemState.established);
  });

  group('unit aggregation', () {
    test('notStarted, partial, and the most urgent member', () {
      final log = Log()
        ..imported(start, span(2, 1, 2, 100))
        ..imported(start, surah(1))
        ..imported(start, surah(112))
        ..memorized(start, surah(113))
        ..imported(start, surah(114), strength: Strength.weak)
        ..memorized(start, span(1, 1, 1, 1));
      final states = deriveStates(plan, log.events, start);
      expect(states.unitState(QuranDivision.surah, 3), UnitState.notStarted);
      expect(states.unitState(QuranDivision.surah, 2), UnitState.partial);
      expect(states.unitState(QuranDivision.surah, 112), UnitState.established);
      expect(
        states.unitState(QuranDivision.surah, 113),
        UnitState.consolidating,
      );
      expect(states.unitState(QuranDivision.surah, 114), UnitState.due);
      // Al-Fatiha: one consolidating ayah among established ones.
      expect(states.unitState(QuranDivision.surah, 1), UnitState.consolidating);
      expect(states.unitState(QuranDivision.juz, 30), UnitState.partial);
    });

    test('due outranks consolidating', () {
      final log = Log()
        ..imported(start, juz(30))
        ..imported(start, surah(113), strength: Strength.weak)
        ..memorized(start, surah(114));
      final states = deriveStates(plan, log.events, start);
      expect(states.unitState(QuranDivision.juz, 30), UnitState.due);
      expect(states.unitState(QuranDivision.hizb, 60), UnitState.due);
    });

    test('counts', () {
      final log = Log()
        ..imported(start, surah(1))
        ..memorized(start, surah(114));
      final counts = deriveStates(plan, log.events, start).counts();
      expect(counts[ItemState.established], 7);
      expect(counts[ItemState.consolidating], 6);
      expect(counts[ItemState.due], 0);
      expect(counts[ItemState.notStarted], Quran.ayahCount - 13);
    });
  });

  test('events after the date are ignored', () {
    final log = Log()..memorized(start.addDays(5), surah(1));
    expect(stateAt(log, start, 1), ItemState.notStarted);
  });
}
