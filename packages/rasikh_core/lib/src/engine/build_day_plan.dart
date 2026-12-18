import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../plan/rest_day.dart';
import '../plan/rule.dart';
import '../quran/madani_layout.dart';
import '../quran/mushaf_layout.dart';
import '../quran/range_set.dart';
import 'activity.dart';
import 'day_plan.dart';
import 'event_view.dart';
import 'material.dart';
import 'near_selection.dart';
import 'new_memorization.dart';
import 'rotation.dart';

/// Builds the suggested tasks of [plan] for [date] from the event log.
///
/// The plan only depends on progress recorded before [date] (see
/// [planningEvents]), so it does not change while the user completes it;
/// `Skipped` events on [date] remove the skipped track or rule.
DayPlan buildDayPlan(
  Plan plan,
  Iterable<Event> events,
  LocalDate date, {
  MushafLayout layout = madaniLayout,
  int hijriOffset = 0,
}) {
  return buildDayPlanSorted(
    plan,
    sortEvents(events),
    date,
    layout,
    Activity(plan, hijriOffset: hijriOffset),
  );
}

/// [buildDayPlan] for events already sorted with [sortEvents], sharing an
/// [activity] helper across days.
DayPlan buildDayPlanSorted(
  Plan plan,
  List<Event> sorted,
  LocalDate date,
  MushafLayout layout,
  Activity activity,
) {
  final restScope = activity.restScope(date);
  if (restScope == RestScope.all) {
    return DayPlan(date: date, restScope: restScope);
  }

  final skipped = [
    for (final e in sorted)
      if (e is Skipped && e.date == date) e,
  ];
  bool isSkipped(Track track, [String? ruleId]) => skipped.any(
    (s) => s.track == track && (s.ruleId == null || s.ruleId == ruleId),
  );

  final state = MaterialState(
    plan: plan,
    sorted: planningEvents(sorted, date),
    date: date,
    layout: layout,
  );
  final tasks = <Task>[];

  if (plan.newTrack.enabled &&
      restScope == null &&
      !isSkipped(Track.newMemorization)) {
    final task = planNewMemorization(plan.newTrack, state);
    if (task != null) tasks.add(task);
  }

  final nearRules = [
    for (final rule in plan.rules)
      if (rule.kind == RuleKind.near &&
          activity.isActive(rule, date) &&
          !isSkipped(Track.near, rule.id))
        rule,
  ];
  if (nearRules.isNotEmpty) {
    final ranges = RangeSet([
      for (final rule in nearRules)
        ...nearSelection(rule.selector, state.sorted, date, layout).ranges,
    ]).intersect(state.memorized);
    if (ranges.isNotEmpty) {
      tasks.add(
        Task(
          track: Track.near,
          ruleIds: [for (final r in nearRules) r.id],
          ranges: ranges,
          pages: layout.pageWeight(ranges),
          info: const NearTaskInfo(),
        ),
      );
    }
  }

  for (final rule in plan.rules) {
    if (rule.kind != RuleKind.rotation ||
        !activity.isActive(rule, date) ||
        isSkipped(Track.far, rule.id)) {
      continue;
    }
    final task = planRotation(rule, state, activity);
    if (task != null) tasks.add(task);
  }

  return DayPlan(date: date, restScope: restScope, tasks: tasks);
}
