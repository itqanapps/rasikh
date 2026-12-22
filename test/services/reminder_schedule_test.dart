import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh/l10n/app_localizations_ar.dart';
import 'package:rasikh/l10n/app_localizations_en.dart';
import 'package:rasikh/services/reminder_schedule.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

RangeSet span(int surah, int from, int to) =>
    RangeSet.of(AyahRef(surah, from).index, AyahRef(surah, to).index);

Task newTask(RangeSet ranges) => Task(
  track: Track.newMemorization,
  ruleIds: const [],
  ranges: ranges,
  pages: 1,
  info: const NewTaskInfo(unit: AmountUnit.ayahs, target: 10),
);

Task revision(RangeSet ranges, {Track track = Track.near}) => Task(
  track: track,
  ruleIds: const ['r'],
  ranges: ranges,
  pages: 1,
  info: const NearTaskInfo(),
);

void main() {
  final ar = ReminderText(AppLocalizationsAr(), DigitStyle.arabicIndic);
  final en = ReminderText(AppLocalizationsEn(), DigitStyle.western);
  final today = LocalDate(2026, 12, 19);
  const time = TimeOfDay(hour: 20, minute: 0);

  DayPlan day(int offset, List<Task> tasks, {RestScope? rest}) =>
      DayPlan(date: today.addDays(offset), restScope: rest, tasks: tasks);

  final busy = [newTask(span(67, 1, 10)), revision(span(66, 1, 12))];

  group('body', () {
    test('new memorization with revisions', () {
      expect(ar.body(busy), 'حفظ: الملك ١–١٠، ومراجعة');
      expect(
        ar.body([...busy, revision(span(2, 1, 5), track: Track.far)]),
        'حفظ: الملك ١–١٠، ومراجعتان',
      );
      expect(
        en.body([...busy, revision(span(2, 1, 5), track: Track.far)]),
        'Memorize: Al-Mulk 1–10, plus 2 revisions',
      );
      expect(en.body(busy), 'Memorize: Al-Mulk 1–10, plus one revision');
    });

    test('new memorization only', () {
      expect(ar.body([newTask(span(67, 1, 10))]), 'حفظ: الملك ١–١٠');
    });

    test('revisions only list their ranges', () {
      expect(
        ar.body([
          revision(span(66, 1, 12)),
          revision(span(2, 1, 5), track: Track.far),
        ]),
        'مراجعة: البقرة ١–٥، التحريم',
      );
      expect(en.body([revision(span(67, 1, 30))]), 'Revise: Al-Mulk');
    });
  });

  group('planReminders', () {
    test('one reminder per day with tasks, at the chosen time', () {
      final schedule = planReminders(
        days: [day(0, busy), day(1, busy), day(2, busy)],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: ar,
      );
      expect(schedule.reminders.map((r) => r.at), [
        DateTime(2026, 12, 19, 20),
        DateTime(2026, 12, 20, 20),
        DateTime(2026, 12, 21, 20),
      ]);
      expect(schedule.reminders.first.id, 20261219);
      expect(schedule.reminders.first.title, 'ورد اليوم');
      expect(schedule.reminders.first.body, 'حفظ: الملك ١–١٠، ومراجعة');
      expect(schedule.todayClear, isFalse);
    });

    test('skips rest days and days with nothing planned', () {
      final schedule = planReminders(
        days: [
          day(0, busy),
          day(1, const [], rest: RestScope.all),
          day(2, const []),
          day(3, busy),
        ],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: ar,
      );
      expect(schedule.reminders.map((r) => r.date), [today, today.addDays(3)]);
    });

    test('a new-only rest day still reminds of its revisions', () {
      final schedule = planReminders(
        days: [
          day(0, [revision(span(66, 1, 12))], rest: RestScope.newOnly),
        ],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: ar,
      );
      expect(schedule.reminders.single.body, 'مراجعة: التحريم');
    });

    test('no reminder today once its time passed or all is done', () {
      final late = planReminders(
        days: [day(0, busy), day(1, busy)],
        now: DateTime(2026, 12, 19, 20, 30),
        time: time,
        text: ar,
      );
      expect(late.reminders.single.date, today.addDays(1));
      expect(late.todayClear, isFalse);

      final done = planReminders(
        days: [day(0, const []), day(1, busy)],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: ar,
      );
      expect(done.reminders.single.date, today.addDays(1));
      expect(done.todayClear, isTrue);
    });

    test('plans at most 14 days ahead', () {
      final schedule = planReminders(
        days: [for (var i = 0; i < 18; i++) day(i, busy)],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: ar,
      );
      expect(schedule.reminders, hasLength(14));
      expect(schedule.reminders.last.date, today.addDays(13));
    });

    test('nothing when reminders are off (no days)', () {
      final schedule = planReminders(
        days: const [],
        now: DateTime(2026, 12, 19, 9),
        time: time,
        text: en,
      );
      expect(schedule.reminders, isEmpty);
      expect(schedule.todayClear, isTrue);
      expect(schedule.channelName, 'Daily reminder');
    });
  });
}
