import 'package:rasikh_core/rasikh_core.dart';

/// Where a day lies relative to today.
enum DayKind { past, today, future }

/// A dot in the day strip: a track that was done or is planned.
class DayMark {
  const DayMark(this.track, {required this.done});

  final Track track;

  /// Filled dot when done, outlined when only planned.
  final bool done;

  @override
  bool operator ==(Object other) =>
      other is DayMark && other.track == track && other.done == done;

  @override
  int get hashCode => Object.hash(track, done);
}

/// One of today's tasks with the events recorded for it today.
class TodayTask {
  const TodayTask(this.task, this.recorded);

  final Task task;

  /// Today's `Memorized`/`Revised` events that count for this task.
  final List<RangeEvent> recorded;

  bool get done => recorded.isNotEmpty;

  /// What was actually recorded.
  RangeSet get recordedRanges => RangeSet([for (final e in recorded) e.range]);
}

/// Everything the Today tab shows, derived from the plan and the event log
/// by the engine.
class TodayView {
  TodayView({
    required this.today,
    required this.plan,
    required List<Event> events,
    this.hijriOffset = 0,
    this.projectionDays = 18,
  }) : events = List.unmodifiable(events);

  final LocalDate today;

  /// The active plan, or null before one is set up.
  final Plan? plan;

  /// The event log in order.
  final List<Event> events;

  final int hijriOffset;

  /// How many days, from today, are projected for the day strip.
  final int projectionDays;

  late final Activity? _activity = plan == null
      ? null
      : Activity(plan!, hijriOffset: hijriOffset);

  /// Day plans from today on, assuming suggestions are done as suggested.
  late final List<DayPlan> projection = plan == null
      ? const []
      : projectDays(
          plan!,
          events,
          today,
          projectionDays,
          hijriOffset: hijriOffset,
        );

  /// Today's plan, or null without a plan.
  DayPlan? get dayPlan => projection.isEmpty ? null : projection.first;

  late final Map<LocalDate, List<Event>> _byDate = () {
    final map = <LocalDate, List<Event>>{};
    for (final e in events) {
      (map[e.date] ??= []).add(e);
    }
    return map;
  }();

  /// Events recorded on [date], in order.
  List<Event> eventsOn(LocalDate date) => _byDate[date] ?? const [];

  /// Today's tasks with what was recorded for each.
  late final List<TodayTask> tasks = [
    for (final task in dayPlan?.tasks ?? const <Task>[])
      TodayTask(task, [
        for (final e in eventsOn(today))
          if (e is RangeEvent && task.isProgress(e)) e,
      ]),
  ];

  /// Tracks the user put off today ("not today").
  List<Skipped> get skippedToday => [
    for (final e in eventsOn(today))
      if (e is Skipped) e,
  ];

  /// Whether every task of today is done (and there is at least one).
  bool get allDone => tasks.isNotEmpty && tasks.every((t) => t.done);

  /// What the plan pauses on [date], if anything.
  RestScope? restScope(LocalDate date) => _activity?.restScope(date);

  /// The one-off rest entry for [date] (e.g. "rest today"), if any.
  RestDay? dateRestOn(LocalDate date) {
    for (final rest in plan?.restDays ?? const <RestDay>[]) {
      if (rest.kind == DateRest(date)) return rest;
    }
    return null;
  }

  DayKind kind(LocalDate date) => date == today
      ? DayKind.today
      : (date < today ? DayKind.past : DayKind.future);

  /// The projected plan of a future [date], or null beyond the projection.
  DayPlan? projected(LocalDate date) {
    final i = date.difference(today);
    return i >= 0 && i < projection.length ? projection[i] : null;
  }

  /// The first day after today with tasks, within the projection, or null.
  /// Rest days and days with nothing planned are skipped.
  DayPlan? get nextUp {
    for (final day in projection.skip(1)) {
      if (day.tasks.isNotEmpty) return day;
    }
    return null;
  }

  /// Progress recorded on [date] (memorized or revised), in order.
  List<RangeEvent> progressOn(LocalDate date) => [
    for (final e in eventsOn(date))
      if (e case Memorized() || Revised()) e as RangeEvent,
  ];

  /// Dots for the day strip: tracks done on past days, today's tasks
  /// (filled once done), and planned tracks on future days.
  List<DayMark> marks(LocalDate date) => _sorted(switch (kind(date)) {
    DayKind.past => _recorded(date),
    DayKind.today => {
      for (final t in tasks) DayMark(t.task.track, done: t.done),
    },
    DayKind.future => {
      for (final t in projected(date)?.tasks ?? const <Task>[])
        DayMark(t.track, done: false),
    },
  });

  /// Dots for what was recorded on [date], whatever was planned. Used for
  /// rest days, which plan nothing but may still have progress.
  List<DayMark> recordedMarks(LocalDate date) => _sorted(_recorded(date));

  Set<DayMark> _recorded(LocalDate date) => {
    for (final e in eventsOn(date))
      if (_trackOf(e) case final track?) DayMark(track, done: true),
  };

  List<DayMark> _sorted(Set<DayMark> marks) =>
      marks.toList()..sort((a, b) => a.track.index.compareTo(b.track.index));

  /// The track a recorded event belongs to, if it is progress. Revisions
  /// from the map belong to no track.
  Track? _trackOf(Event e) => switch (e) {
    Memorized() => Track.newMemorization,
    Revised(source: RevisionSource.map) => null,
    Revised(:final ruleId) => _isNearRule(ruleId) ? Track.near : Track.far,
    _ => null,
  };

  bool _isNearRule(String? ruleId) {
    if (ruleId == null) return true;
    for (final rule in plan?.rules ?? const <Rule>[]) {
      if (rule.id == ruleId) return rule.kind == RuleKind.near;
    }
    return false;
  }
}
