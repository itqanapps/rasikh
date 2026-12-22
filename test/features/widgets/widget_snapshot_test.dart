import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/features/today/today_view.dart';
import 'package:rasikh/features/widgets/widget_snapshot.dart';
import 'package:rasikh/l10n/app_localizations.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../helpers/app.dart';
import '../today_fixture.dart';

/// A view whose today's tasks are given directly.
class _FixedTasksView extends TodayView {
  _FixedTasksView(this._tasks, {required super.plan})
    : super(today: testToday, events: const []);

  final List<TodayTask> _tasks;

  @override
  List<TodayTask> get tasks => _tasks;
}

void main() {
  setUpAll(initializeDateFormatting);

  final created = LocalDate(2026, 12, 10);
  final plan = PlanPreset.starter.build(
    id: 'p',
    name: 'starter',
    createdAt: created,
  );
  final t = DateTime.utc(2026, 12, 10);
  final history = <Event>[
    Imported(
      id: 'i1',
      date: created,
      createdAt: t,
      range: madaniLayout.unitRange(QuranDivision.juz, 30),
      strength: Strength.solid,
    ),
    Memorized(
      id: 'm1',
      date: testToday.addDays(-2),
      createdAt: t,
      range: span(1, 1, 1, 5),
    ),
    Memorized(
      id: 'm2',
      date: testToday.addDays(-1),
      createdAt: t,
      range: span(1, 6, 1, 7),
    ),
  ];

  Map<String, Object?> snapshot({
    Plan? withPlan,
    List<Event> extra = const [],
    AppSettings settings = const AppSettings(),
    TodayView? view,
    bool noPlan = false,
  }) {
    final language = settings.language;
    return buildWidgetSnapshot(
      view:
          view ??
          TodayView(
            today: testToday,
            plan: noPlan ? null : (withPlan ?? plan),
            events: [...history, ...extra],
          ),
      settings: settings,
      l10n: lookupAppLocalizations(Locale(language.name)),
    );
  }

  List<Map<String, Object?>> days(Map<String, Object?> s) =>
      (s['days']! as List).cast<Map<String, Object?>>();

  List<Map<String, Object?>> tasksOf(Map<String, Object?> day) =>
      (day['tasks']! as List).cast<Map<String, Object?>>();

  test('covers today and the next seven days', () {
    final s = snapshot();
    expect(s['version'], widgetSnapshotVersion);
    expect(s['rtl'], isTrue);
    expect(s.containsKey('dynamicColors'), isFalse);
    expect(days(s).map((d) => d['date']), [
      for (var i = 0; i < 8; i++) testToday.addDays(i).toIso(),
    ]);
  });

  test('tasks left: count, names and ranges in Arabic', () {
    final today = days(snapshot()).first;
    expect(today['state'], 'tasks');
    expect(today['title'], 'ورد اليوم');
    expect(today['shortTitle'], 'ورد اليوم');
    expect(today['count'], '٣');
    expect(today['ofTotal'], 'من ٣');
    expect(today['remaining'], 'متبقٍ ٣ من ٣');
    expect(today['leftToday'], 'متبقٍ اليوم');
    expect(today['more'], isNull);
    final tasks = tasksOf(today);
    expect(tasks.map((t) => t['track']), ['new', 'near', 'far']);
    expect(tasks.first['label'], 'حفظ جديد');
    expect(tasks.first['range'], 'البقرة ١–٥');
    expect(tasks.first['short'], 'البقرة ١–٥');
    // Near revision goes by its name on the small widget.
    expect(tasks[1]['short'], 'مراجعة قريبة');
    expect(tasks.every((t) => t['done'] == false), isTrue);
  });

  test('a done task stays listed, marked done, and the count drops', () {
    final today = days(
      snapshot(
        extra: [
          Memorized(
            id: 'm3',
            date: testToday,
            createdAt: t,
            range: span(2, 1, 2, 5),
          ),
        ],
      ),
    ).first;
    expect(today['state'], 'tasks');
    expect(today['count'], '٢');
    expect(today['remaining'], 'متبقٍ ٢ من ٣');
    final first = tasksOf(today).first;
    expect(first['done'], isTrue);
    expect(first['range'], 'البقرة ١–٥');
  });

  test('all done', () {
    final view = TodayView(today: testToday, plan: plan, events: history);
    final done = [
      for (final task in view.tasks)
        if (task.task.track == Track.newMemorization)
          Memorized(
            id: 'd${task.task.track.index}',
            date: testToday,
            createdAt: t,
            range: task.task.ranges.ranges.first,
          )
        else
          Revised(
            id: 'd${task.task.track.index}',
            date: testToday,
            createdAt: t,
            range: task.task.ranges.ranges.first,
            ruleId: task.task.ruleIds.first,
          ),
    ];
    final today = days(snapshot(extra: done)).first;
    expect(today['state'], 'done');
    expect(today['heading'], 'تمّ الكل');
    expect(today['doneCount'], '٣ من ٣');
    expect(today['body'], 'اكتمل ورد اليوم. بارك الله فيك.');
  });

  test('more than three tasks: three are shown and the rest summed up', () {
    final base = TodayView(today: testToday, plan: plan, events: history);
    final four = [...base.tasks, base.tasks.last];
    final today = days(snapshot(view: _FixedTasksView(four, plan: plan))).first;
    expect(tasksOf(today), hasLength(4));
    expect(today['more'], 'و١ أخرى');
    expect(today['remaining'], 'متبقٍ ٤ من ٤');
  });

  test('rest day: leaf state with the next day up', () {
    final s = snapshot(
      withPlan: plan.copyWith(
        restDays: [RestDay(id: 'r', kind: DateRest(testToday))],
      ),
    );
    final today = days(s).first;
    expect(today['state'], 'rest');
    expect(today['title'], 'يوم راحة');
    expect(today['shortTitle'], 'يوم راحة');
    expect(today['body'], startsWith('لا مهام اليوم.'));
    expect(tasksOf(today), isEmpty);
    final next = today['next']! as Map<String, Object?>;
    expect(next['heading'], 'التالي: غدًا');
    expect(next['day'], 'غدًا');
    expect(next['date'], testToday.addDays(1).toIso());
    expect(next['range'], isNotEmpty);
  });

  test('next up after a rest of two days shows the date', () {
    final s = snapshot(
      withPlan: plan.copyWith(
        restDays: [
          RestDay(id: 'a', kind: DateRest(testToday)),
          RestDay(id: 'b', kind: DateRest(testToday.addDays(1))),
        ],
      ),
    );
    final next = days(s).first['next']! as Map<String, Object?>;
    expect(next['date'], testToday.addDays(2).toIso());
    expect(next['heading'], startsWith('التالي: الاثنين'));
  });

  test('no plan: setup prompt on every day', () {
    final s = snapshot(noPlan: true);
    for (final day in days(s)) {
      expect(day['state'], 'noPlan');
      expect(day['action'], 'إعداد الخطة');
      expect(day['heading'], 'لا خطة بعد');
    }
  });

  test('later days are projected, nothing done yet', () {
    final s = snapshot(
      extra: [
        Memorized(
          id: 'm3',
          date: testToday,
          createdAt: t,
          range: span(2, 1, 2, 5),
        ),
      ],
    );
    final tomorrow = days(s)[1];
    expect(tomorrow['state'], 'tasks');
    expect(tasksOf(tomorrow).every((t) => t['done'] == false), isTrue);
    expect(tasksOf(tomorrow).first['range'], 'البقرة ٦–١٠');
    expect(tomorrow['count'], tomorrow['ofTotal'].toString().substring(3));
  });

  test('week strip starts on the week start and marks the day', () {
    // Saturday 19 December; the week starts on Sunday by default.
    final week = (days(snapshot()).first['week']! as List)
        .cast<Map<String, Object?>>();
    expect(week, hasLength(7));
    expect(week.first['date'], LocalDate(2026, 12, 13).toIso());
    expect(week.last['date'], testToday.toIso());
    expect(week.last['current'], isTrue);
    expect(week.where((d) => d['current'] == true), hasLength(1));
    expect(week.first['weekday'], 'ح');
    // Yesterday: new memorization recorded.
    final yesterday = week[5]['dots']! as List;
    expect(yesterday, [
      {'track': 'new', 'done': true},
    ]);
    // Today: planned, outlined.
    expect((week.last['dots']! as List).first, {'track': 'new', 'done': false});

    final monday =
        days(
              snapshot(
                settings: const AppSettings().copyWith(
                  SettingKeys.weekStart,
                  DateTime.monday,
                ),
              ),
            ).first['week']!
            as List;
    expect((monday.first as Map)['date'], LocalDate(2026, 12, 14).toIso());
  });

  test('rest days in the week strip carry the leaf', () {
    final s = snapshot(
      withPlan: plan.copyWith(
        restDays: [RestDay(id: 'r', kind: DateRest(testToday.addDays(2)))],
      ),
    );
    // Monday 21 December, in the week of the entry for that day.
    final entry = days(s)[2];
    final week = (entry['week']! as List).cast<Map<String, Object?>>();
    final rest = week.firstWhere((d) => d['date'] == entry['date']);
    expect(rest['rest'], isTrue);
    expect(rest['current'], isTrue);
    expect(week.where((d) => d['after'] == true), hasLength(5));
  });

  test('English, Western digits, Gregorian dates', () {
    var settings = const AppSettings()
        .copyWith(SettingKeys.language, AppLanguage.en)
        .copyWith(SettingKeys.digits, DigitStyle.western)
        .copyWith(SettingKeys.calendarDisplay, CalendarDisplay.gregorian);
    final s = snapshot(settings: settings);
    expect(s['rtl'], isFalse);
    expect(s['language'], 'en');
    final today = days(s).first;
    expect(today['title'], "Today's portion");
    // Two cells wide shows the short title.
    expect(today['shortTitle'], 'Today');
    expect(today['remaining'], '3 of 3 left');
    expect(tasksOf(today).first['label'], 'New memorization');
    // Surah names stay in Arabic script, digits follow the setting.
    expect(tasksOf(today).first['range'], 'Al-Baqarah 1–5');
    final week = (today['week']! as List).cast<Map<String, Object?>>();
    expect(week.last['day'], '19');
    expect(week.last['weekday'], 'Sat');
    // The footer label starts its line; the heading reads it mid-sentence.
    final next = today['next']! as Map<String, Object?>;
    expect(next['day'], 'Tomorrow');
    expect(next['heading'], 'Next: tomorrow');

    settings = settings.copyWith(SettingKeys.digits, DigitStyle.arabicIndic);
    final arabicDigits = days(snapshot(settings: settings)).first;
    expect(arabicDigits['remaining'], '٣ of ٣ left');
  });

  test('Hijri day numbers by default', () {
    final week = (days(snapshot()).first['week']! as List)
        .cast<Map<String, Object?>>();
    // 19 December 2026 is 10 Rajab 1448 (Umm al-Qura).
    expect(week.last['day'], '١٠');
  });
}
