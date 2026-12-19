import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../plan/rest_day.dart';
import '../quran/range_set.dart';

/// What the engine suggests for one day.
final class DayPlan {
  /// Creates a day plan.
  const DayPlan({required this.date, this.restScope, this.tasks = const []});

  /// The day.
  final LocalDate date;

  /// What is paused on this day, or null if it is not a rest day.
  final RestScope? restScope;

  /// Suggested tasks: new memorization first, then near, then one far task
  /// per rotation rule (in plan order).
  final List<Task> tasks;

  /// The task of [track], or the first one for [Track.far].
  Task? taskFor(Track track) {
    for (final t in tasks) {
      if (t.track == track) return t;
    }
    return null;
  }

  @override
  String toString() => 'DayPlan($date, rest: $restScope, $tasks)';
}

/// One suggested task.
final class Task {
  /// Creates a task.
  const Task({
    required this.track,
    required this.ruleIds,
    required this.ranges,
    required this.pages,
    required this.info,
  });

  /// The track this task belongs to.
  final Track track;

  /// Rules that produced it (empty for new memorization).
  final List<String> ruleIds;

  /// The ayahs to memorize or revise.
  final RangeSet ranges;

  /// Page weight of [ranges].
  final double pages;

  /// Display facts.
  final TaskInfo info;

  /// Whether the recorded event [e] counts as progress on this task: any
  /// `Memorized` for new memorization; a `Revised` with one of the task's
  /// rule ids, or (near only) without a rule id. Revisions from the map
  /// never count.
  bool isProgress(Event e) => switch ((track, e)) {
    (Track.newMemorization, Memorized()) => true,
    (_, Revised(source: RevisionSource.map)) => false,
    (Track.near, Revised(:final ruleId)) =>
      ruleId == null || ruleIds.contains(ruleId),
    (Track.far, Revised(:final ruleId)) => ruleIds.contains(ruleId),
    _ => false,
  };

  @override
  String toString() => 'Task(${track.jsonName}, $ruleIds, $ranges)';
}

/// Display facts attached to a task.
sealed class TaskInfo {
  const TaskInfo();
}

/// Facts about a new-memorization task.
final class NewTaskInfo extends TaskInfo {
  /// Creates the info.
  const NewTaskInfo({required this.unit, required this.target});

  /// Unit of the daily target.
  final AmountUnit unit;

  /// Daily target in [unit].
  final int target;
}

/// Facts about the merged near-revision task.
final class NearTaskInfo extends TaskInfo {
  /// Creates the info.
  const NearTaskInfo();
}

/// Facts about a rotation (far revision) task.
final class FarTaskInfo extends TaskInfo {
  /// Creates the info.
  const FarTaskInfo({
    required this.cycle,
    required this.cycleStart,
    required this.cycleDay,
    required this.cycleLength,
    required this.stepPages,
    required this.targetPages,
    required this.poolPages,
    required this.remainingPages,
    required this.missedDays,
  });

  /// Cycle number, starting at 1.
  final int cycle;

  /// First day of the current cycle.
  final LocalDate cycleStart;

  /// Day of the cycle (calendar days, 1 = [cycleStart]).
  final int cycleDay;

  /// Cycle length in calendar days, or null if it cannot be reached (a
  /// cadence that never matches).
  final int? cycleLength;

  /// Planned pages per active day: pool pages divided by the cycle's active
  /// days, or the fixed amount.
  final double stepPages;

  /// Pages from the task start to today's target, before boundary snapping.
  final double targetPages;

  /// Page weight of the whole pool.
  final double poolPages;

  /// Page weight left in the cycle, from the task start.
  final double remainingPages;

  /// Active days without revision since the rule's last revision in this
  /// cycle (or since the cycle start).
  final int missedDays;
}
