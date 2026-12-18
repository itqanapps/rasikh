import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../quran/madani_layout.dart';
import '../quran/mushaf_layout.dart';
import 'activity.dart';
import 'build_day_plan.dart';
import 'day_plan.dart';
import 'event_view.dart';

/// Plans [count] consecutive days starting at [from], assuming every
/// suggestion is done exactly as suggested.
///
/// After each day, synthetic `Memorized`/`Revised` events for its tasks are
/// added (dated that day) before the next day is built. A track the user
/// already recorded progress for on a day keeps the real events instead.
/// Callers pass `from` = today; past days come from real events.
List<DayPlan> projectDays(
  Plan plan,
  Iterable<Event> events,
  LocalDate from,
  int count, {
  MushafLayout layout = madaniLayout,
  int hijriOffset = 0,
}) {
  final activity = Activity(plan, hijriOffset: hijriOffset);
  var sorted = sortEvents(events);
  final days = <DayPlan>[];
  var serial = 0;
  for (var i = 0; i < count; i++) {
    final date = from.addDays(i);
    final day = buildDayPlanSorted(plan, sorted, date, layout, activity);
    days.add(day);

    final recorded = [
      for (final e in sorted)
        if (e.date == date && (e is Memorized || e is Revised)) e,
    ];
    bool hasProgress(Task task) => recorded.any(
      (e) => switch ((task.track, e)) {
        (Track.newMemorization, Memorized()) => true,
        (Track.near, Revised(:final ruleId)) =>
          ruleId == null || task.ruleIds.contains(ruleId),
        (Track.far, Revised(:final ruleId)) => task.ruleIds.contains(ruleId),
        _ => false,
      },
    );

    for (final task in day.tasks) {
      if (hasProgress(task)) continue;
      for (final range in task.ranges.ranges) {
        final id = 'projected-${date.toIso()}-${serial++}';
        // Sorts after any real event of the same day.
        final createdAt = DateTime.utc(9999)
            .add(Duration(microseconds: serial));
        sorted.add(switch (task.track) {
          Track.newMemorization => Memorized(
            id: id,
            date: date,
            createdAt: createdAt,
            range: range,
          ),
          Track.near => Revised(
            id: id,
            date: date,
            createdAt: createdAt,
            range: range,
          ),
          Track.far => Revised(
            id: id,
            date: date,
            createdAt: createdAt,
            range: range,
            ruleId: task.ruleIds.single,
          ),
        });
      }
    }
    // Real events dated after [date] must stay after the synthetic ones.
    sorted = sortEvents(sorted);
  }
  return days;
}
