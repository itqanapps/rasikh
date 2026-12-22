import 'package:rasikh_core/rasikh_core.dart';

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/dates.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/plan_text.dart';
import '../../shared/format/ranges.dart';
import '../progress/progress_view.dart';
import '../today/today_view.dart';
import 'widget_progress.dart';

/// Version of the snapshot format read by the native widget.
const widgetSnapshotVersion = 1;

/// Days covered by a snapshot: today and the next seven, so the widget
/// still shows the right day after midnight without the app.
const widgetSnapshotDays = 8;

/// What the home-screen widget shows on a day.
enum WidgetDayState {
  /// Tasks, some still left.
  tasks,

  /// Every task done.
  done,

  /// A full rest day.
  rest,

  /// No tasks and no rest (nothing planned).
  empty,

  /// No plan set up yet.
  noPlan,
}

/// Builds the home-screen widget snapshot: a JSON-ready map with one entry
/// per day from [view]'s today on, every text already localized and
/// formatted (digits, calendar), so the native side only lays it out.
/// With [progress], it also carries the Progress widget's state split.
Map<String, Object?> buildWidgetSnapshot({
  required TodayView view,
  required AppSettings settings,
  required AppLocalizations l10n,
  ProgressView? progress,
  int days = widgetSnapshotDays,
}) {
  final b = _Builder(view, settings, l10n);
  return {
    'version': widgetSnapshotVersion,
    'language': settings.language.name,
    'rtl': settings.language == AppLanguage.ar,
    'appName': l10n.appTitle,
    'stale': l10n.widgetStale,
    'days': [for (var i = 0; i < days; i++) b.day(view.today.addDays(i))],
    if (progress != null)
      'progress': buildWidgetProgress(
        view: progress,
        settings: settings,
        l10n: l10n,
      ),
  };
}

class _Builder {
  _Builder(this.view, this.settings, this.l10n)
    : ranges = RangeFormatter(l10n, settings.digits),
      dates = DateFormatter.fromSettings(l10n, settings);

  final TodayView view;
  final AppSettings settings;
  final AppLocalizations l10n;
  final RangeFormatter ranges;
  final DateFormatter dates;

  /// Tasks shown before the rest are summed up as «و١ أخرى».
  static const shownTasks = 3;

  String _n(int value) => formatInt(value, settings.digits);

  Map<String, Object?> day(LocalDate date) {
    if (view.plan == null) {
      return {
        'date': date.toIso(),
        'state': WidgetDayState.noPlan.name,
        'title': l10n.appTitle,
        'shortTitle': l10n.appTitle,
        'heading': l10n.todayNoPlan,
        'body': l10n.todayNoPlanBody,
        'action': l10n.todaySetUpPlan,
      };
    }
    final rest = view.restScope(date) == RestScope.all;
    final tasks = rest ? const <_DayTask>[] : _tasks(date);
    final left = tasks.where((t) => !t.done).length;
    final state = rest
        ? WidgetDayState.rest
        : tasks.isEmpty
        ? WidgetDayState.empty
        : left == 0
        ? WidgetDayState.done
        : WidgetDayState.tasks;
    final next = _nextUp(date);
    return {
      'date': date.toIso(),
      'state': state.name,
      'title': rest ? l10n.restDayTitle : l10n.todayWird,
      'shortTitle': rest ? l10n.restDayTitle : l10n.widgetTodayShort,
      'heading': state == WidgetDayState.done ? l10n.todayAllDoneShort : null,
      'body': switch (state) {
        WidgetDayState.done => l10n.todayAllDone,
        WidgetDayState.rest => l10n.restDayBody,
        WidgetDayState.empty => l10n.todayNothingPlanned,
        _ => null,
      },
      'remaining': l10n.todayRemaining(_n(left), _n(tasks.length)),
      'count': _n(left),
      'ofTotal': l10n.widgetOfTotal(_n(tasks.length)),
      'leftToday': l10n.widgetLeftToday,
      'doneCount': l10n.widgetCount(_n(tasks.length - left), _n(tasks.length)),
      'tasks': [for (final t in tasks) t.toJson()],
      'more': tasks.length > shownTasks
          ? l10n.widgetMoreTasks(_n(tasks.length - shownTasks))
          : null,
      'next': next,
      'week': _week(date),
    };
  }

  /// The tasks of [date]: today's with what is done, later days as
  /// projected (nothing done yet).
  List<_DayTask> _tasks(LocalDate date) {
    if (date == view.today) {
      return [
        for (final t in view.tasks)
          _task(t.task, done: t.done, shown: t.done ? t.recordedRanges : null),
      ];
    }
    return [
      for (final t in view.projected(date)?.tasks ?? const <Task>[])
        _task(t, done: false),
    ];
  }

  _DayTask _task(Task task, {required bool done, RangeSet? shown}) {
    final range = ranges.ranges(shown ?? task.ranges);
    final label = l10n.trackLabel(task.track);
    return _DayTask(
      track: task.track,
      label: label,
      range: range,
      // Near revision reads best by its name on the small widget.
      short: task.track == Track.near ? label : range,
      done: done,
    );
  }

  /// The first day after [date] with tasks, with its first task.
  Map<String, Object?>? _nextUp(LocalDate date) {
    for (final day in view.projection) {
      if (day.date <= date || day.tasks.isEmpty) continue;
      final tomorrow = day.date == date.addDays(1);
      final dayLabel = tomorrow ? l10n.restTomorrow : dates.short(day.date);
      final task = _task(day.tasks.first, done: false);
      return {
        'date': day.date.toIso(),
        // Starts the footer line, so capitalized.
        'day': tomorrow ? l10n.widgetTomorrow : dayLabel,
        ...task.toJson(),
        'heading': l10n.restNextUp(dayLabel),
      };
    }
    return null;
  }

  /// The week around [date], from the week start setting: what was done
  /// on past days, what is planned later, a leaf on rest days.
  List<Map<String, Object?>> _week(LocalDate date) {
    final start = date.addDays(-((date.weekday - settings.weekStart) % 7));
    return [for (var i = 0; i < 7; i++) _weekDay(start.addDays(i), date)];
  }

  Map<String, Object?> _weekDay(LocalDate day, LocalDate current) {
    final rest = view.restScope(day) == RestScope.all;
    final marks = rest ? view.recordedMarks(day) : view.marks(day);
    return {
      'date': day.toIso(),
      'weekday': dates.weekdayShort(day),
      'day': dates.dayNumber(day),
      'current': day == current,
      'after': day > current,
      'rest': rest,
      'dots': [
        for (final m in marks) {'track': _trackId(m.track), 'done': m.done},
      ],
    };
  }
}

String _trackId(Track track) => switch (track) {
  Track.newMemorization => 'new',
  Track.near => 'near',
  Track.far => 'far',
};

class _DayTask {
  const _DayTask({
    required this.track,
    required this.label,
    required this.range,
    required this.short,
    required this.done,
  });

  final Track track;
  final String label;
  final String range;
  final String short;
  final bool done;

  Map<String, Object?> toJson() => {
    'track': _trackId(track),
    'label': label,
    'range': range,
    'short': short,
    'done': done,
  };
}
