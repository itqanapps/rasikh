import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../plan/rule.dart';
import '../plan/sizing.dart';
import 'activity.dart';
import 'day_plan.dart';
import 'material.dart';
import 'rotation_cycle.dart';
import 'snapping.dart';

/// Cycle length of rotation [rule] in calendar days for a cycle starting on
/// [start] over [poolPages] pages, or null if the cadence never reaches it.
///
/// For a fixed amount the cycle takes `ceil(poolPages / pages)` active days,
/// converted to calendar days.
int? cycleLengthDays(
  Rule rule,
  double poolPages,
  LocalDate start,
  Activity activity,
) {
  switch (rule.sizing!) {
    case FixedCycle(:final days):
      return days;
    case FixedAmount(:final pages):
      final needed = (poolPages / pages - 1e-9).ceil();
      if (needed <= 0) return 1;
      final end = activity.nthActiveDay(rule, start, needed);
      return end == null ? null : end.difference(start) + 1;
  }
}

/// Builds the far task of rotation [rule] for the planning [state] (whose
/// events are the plan's planning events for `state.date`).
///
/// Targets are cumulative positions (page weight from the start of the
/// cycle's order), so snapping errors do not accumulate and a fixed cycle
/// without misses ends exactly on its last active day.
Task? planRotation(Rule rule, MaterialState state, Activity activity) {
  final pool = rotationPool(rule, state);
  if (pool.isEmpty) return null;
  final date = state.date;
  final policy = activity.plan.missedPolicy;

  var cycle = replayCycle(rule, pool, state);
  var cycleStart = _adjustedStart(rule, cycle, date, activity);
  // Under skip, a cycle whose calendar window has passed is over: the rest
  // is left for the next cycle, which starts today.
  final sizing = rule.sizing!;
  if (sizing is FixedCycle &&
      policy == MissedPolicy.skip &&
      date > cycleStart.addDays(sizing.days - 1) &&
      cycle.pointer > 0) {
    cycleStart = date;
    cycle = cycle.next(date, pool, state);
  }

  final missed = activity.activeDays(
    rule,
    cycle.lastRevision == null || cycle.lastRevision! < cycleStart
        ? cycleStart
        : cycle.lastRevision!.addDays(1),
    date.addDays(-1),
  );
  final order = cycle.order;
  final total = order.total;
  final pointerPos = order.positions[cycle.pointer];
  var start = cycle.pointer;
  final double step;
  double target;

  switch (sizing) {
    case FixedAmount(:final pages):
      step = pages.toDouble();
      target = pointerPos + step;
    case FixedCycle(:final days):
      final cycleEnd = cycleStart.addDays(days - 1);
      final active = activity.activeDays(rule, cycleStart, cycleEnd);
      step = total / (active < 1 ? 1 : active);
      final k = cycle.revisionDays + 1;
      double shiftTarget() =>
          k >= active ? (k == active ? total : pointerPos + step) : k * step;
      switch (policy) {
        case MissedPolicy.shift:
          target = shiftTarget();
        case MissedPolicy.spread:
          final left = activity.activeDays(rule, date, cycleEnd);
          target = left < 1
              ? shiftTarget()
              : pointerPos + (total - pointerPos) / left;
        case MissedPolicy.skip:
          final due = activity.activeDays(rule, cycleStart, date);
          if (due > 1) {
            final behind = snapEnd(
              order,
              start: 0,
              target: (due - 1) * step,
              window: step / 2,
              boundary: activity.plan.boundary,
            );
            if (behind + 1 > start) start = behind + 1;
          }
          target = due >= active ? total : due * step;
      }
  }
  if (start >= order.length) return null;
  final startPos = order.positions[start];
  if (target <= startPos + 1e-9) target = startPos + step;
  if (target > total) target = total;

  final end = snapEnd(
    order,
    start: start,
    target: target,
    window: step / 2,
    boundary: activity.plan.boundary,
  );
  final ranges = order.slice(start, end);
  return Task(
    track: Track.far,
    ruleIds: [rule.id],
    ranges: ranges,
    pages: state.layout.pageWeight(ranges),
    info: FarTaskInfo(
      cycle: cycle.cycle,
      cycleStart: cycleStart,
      cycleDay: date.difference(cycleStart) + 1,
      cycleLength: cycleLengthDays(rule, total, cycleStart, activity),
      stepPages: step,
      targetPages: target - startPos,
      poolPages: total,
      remainingPages: total - startPos,
      missedDays: missed,
    ),
  );
}

/// A first cycle whose whole window passed before the rule's first revision
/// starts at that revision (or today when there is none yet).
LocalDate _adjustedStart(
  Rule rule,
  CycleState cycle,
  LocalDate date,
  Activity activity,
) {
  if (cycle.cycle != 1) return cycle.cycleStart;
  final firstStart = cycle.firstRevision ?? date;
  final length = cycleLengthDays(
    rule,
    cycle.order.total,
    cycle.cycleStart,
    activity,
  );
  return length != null && firstStart.difference(cycle.cycleStart) >= length
      ? firstStart
      : cycle.cycleStart;
}
