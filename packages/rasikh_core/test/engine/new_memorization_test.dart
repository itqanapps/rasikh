import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final day1 = d('2027-01-02');
  final day2 = day1.addDays(1);

  Plan planWith(NewTrack track, {List<RestDay> restDays = const []}) => Plan(
    id: 'p',
    name: 'new',
    newTrack: track,
    restDays: restDays,
    createdAt: day1,
  );
  final fiveAyahs = planWith(const NewTrack(enabled: true, value: 5));

  Task? newTask(Plan plan, Log log, LocalDate date) =>
      buildDayPlan(plan, log.events, date).taskFor(Track.newMemorization);

  group('ayah amounts', () {
    test('starts at the first ayah with no history', () {
      expect(
        newTask(fiveAyahs, Log(), day1)!.ranges,
        RangeSet.single(span(1, 1, 1, 5)),
      );
    });

    test('stops at the end of the surah', () {
      final log = Log()..memorized(day1, span(1, 1, 1, 5));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(1, 6, 1, 7)),
      );
    });

    test('continues into the next surah', () {
      final log = Log()..memorized(day1, surah(1));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 1, 2, 5)),
      );
    });

    test('starts at startAt while nothing is memorized', () {
      final plan = planWith(
        NewTrack(enabled: true, startAt: AyahRef(67, 1).index),
      );
      expect(
        newTask(plan, Log(), day1)!.ranges,
        RangeSet.single(span(67, 1, 67, 5)),
      );
    });

    test('startAt skips memorized material', () {
      final plan = planWith(
        NewTrack(enabled: true, startAt: AyahRef(67, 1).index),
      );
      final log = Log()..imported(day1, span(67, 1, 67, 10));
      expect(
        newTask(plan, log, day1)!.ranges,
        RangeSet.single(span(67, 11, 67, 15)),
      );
    });

    test('memorization history takes precedence over startAt', () {
      final plan = planWith(
        NewTrack(enabled: true, startAt: AyahRef(67, 1).index),
      );
      final log = Log()..memorized(day1, span(2, 1, 2, 5));
      expect(
        newTask(plan, log, day2)!.ranges,
        RangeSet.single(span(2, 6, 2, 10)),
      );
    });

    test('follows the most recent memorization, not the first gap', () {
      final log = Log()
        ..memorized(day1, span(2, 1, 2, 5))
        ..memorized(day1, span(78, 1, 78, 10));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(78, 11, 78, 15)),
      );
    });

    test('skips memorized material after the cursor', () {
      final log = Log()
        ..imported(day1, span(2, 6, 2, 20))
        ..memorized(day1, span(2, 1, 2, 5));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 21, 2, 25)),
      );
    });

    test('stops before memorized material', () {
      final log = Log()
        ..imported(day1, span(2, 8, 2, 20))
        ..memorized(day1, span(2, 1, 2, 5));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 6, 2, 7)),
      );
    });

    test('without memorization events starts at the first gap', () {
      final log = Log()..imported(day1, AyahRange(1, idx(2, 100)));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 101, 2, 105)),
      );
    });

    test('wraps to the first unmemorized ayah after the end of the Quran', () {
      final log = Log()
        ..imported(day1, AyahRange(1, idx(2, 10)))
        ..memorized(day1, surah(114));
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 11, 2, 15)),
      );
    });

    test(
      'wraps when the cursor is inside memorized material up to the end',
      () {
        final log = Log()
          ..imported(day1, juz(30))
          ..memorized(day1, surah(77));
        expect(
          newTask(fiveAyahs, log, day2)!.ranges,
          RangeSet.single(span(1, 1, 1, 5)),
        );
      },
    );

    test('no task when everything is memorized', () {
      final log = Log()..imported(day1, Quran.all);
      expect(newTask(fiveAyahs, log, day2), isNull);
    });

    test('no task once the last unmemorized part is memorized', () {
      final log = Log()
        ..imported(day1, AyahRange(1, surah(113).end))
        ..memorized(day1, surah(114));
      expect(wholeQuranMemorized(log.events), isTrue);
      expect(newTask(fiveAyahs, log, day2), isNull);
      final days = projectDays(fiveAyahs, log.events, day2, 14);
      expect(
        days.where((d) => d.taskFor(Track.newMemorization) != null),
        isEmpty,
      );
    });

    test('whole Quran memorized only when every ayah is', () {
      final log = Log()..imported(day1, AyahRange(1, surah(113).end));
      expect(wholeQuranMemorized(log.events), isFalse);
      expect(memorizedRanges(log.events).size, surah(113).end);
    });

    test('memorizing again after unmarking', () {
      final log = Log()
        ..memorized(day1, surah(1))
        ..unmarked(day1, surah(1));
      // The cursor follows the last Memorized event (after al-Fatiha).
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(2, 1, 2, 5)),
      );
    });
  });

  group('page amounts', () {
    final onePage = planWith(
      const NewTrack(enabled: true, unit: AmountUnit.pages, value: 1),
    );
    final twoPages = planWith(
      const NewTrack(enabled: true, unit: AmountUnit.pages, value: 2),
    );

    test('to the end of the current page', () {
      final log = Log()..memorized(day1, span(2, 1, 2, 3));
      expect(
        newTask(onePage, log, day2)!.ranges,
        RangeSet.single(span(2, 4, 2, 5)),
      );
    });

    test('n pages ends at the end of the page n-1 pages later', () {
      final log = Log()..memorized(day1, span(2, 1, 2, 3));
      // Page 2 is 2:1-2:5, page 3 is 2:6-2:16.
      expect(
        newTask(twoPages, log, day2)!.ranges,
        RangeSet.single(span(2, 4, 2, 16)),
      );
    });

    test('crosses surah ends', () {
      final log = Log()..memorized(day1, span(112, 1, 112, 4));
      expect(
        newTask(twoPages, log, day2)!.ranges,
        RangeSet.single(span(113, 1, 114, 6)),
      );
    });

    test('stops before memorized material', () {
      final log = Log()
        ..imported(day1, span(2, 10, 2, 50))
        ..memorized(day1, span(2, 1, 2, 3));
      expect(
        newTask(twoPages, log, day2)!.ranges,
        RangeSet.single(span(2, 4, 2, 9)),
      );
    });

    test('reports the page weight', () {
      final task = newTask(onePage, Log(), day1)!;
      expect(task.ranges, RangeSet.single(pages(1)));
      expect(task.pages, closeTo(1, 1e-9));
      expect((task.info as NewTaskInfo).unit, AmountUnit.pages);
    });
  });

  group('when there is no task', () {
    test('disabled track', () {
      final plan = planWith(const NewTrack(enabled: false));
      expect(newTask(plan, Log(), day1), isNull);
    });

    test('rest day for new memorization only', () {
      final plan = planWith(
        const NewTrack(enabled: true),
        restDays: [
          RestDay(id: 'r', kind: DateRest(day1), scope: RestScope.newOnly),
        ],
      );
      expect(newTask(plan, Log(), day1), isNull);
      expect(newTask(plan, Log(), day2), isNotNull);
    });

    test('skipped today', () {
      final log = Log()..skipped(day1, Track.newMemorization);
      expect(newTask(fiveAyahs, log, day1), isNull);
      expect(newTask(fiveAyahs, log, day2), isNotNull);
    });
  });

  group('stability during the day', () {
    test("today's memorization does not change today's suggestion", () {
      final log = Log()..memorized(day1, span(1, 1, 1, 3));
      expect(
        newTask(fiveAyahs, log, day1)!.ranges,
        RangeSet.single(span(1, 1, 1, 5)),
      );
      expect(
        newTask(fiveAyahs, log, day2)!.ranges,
        RangeSet.single(span(1, 4, 1, 7)),
      );
    });

    test('material imported today is taken into account today', () {
      final log = Log()..imported(day1, surah(1));
      expect(
        newTask(fiveAyahs, log, day1)!.ranges,
        RangeSet.single(span(2, 1, 2, 5)),
      );
    });
  });
}
