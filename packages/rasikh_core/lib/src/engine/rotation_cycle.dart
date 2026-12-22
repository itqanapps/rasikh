import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/rule.dart';
import '../plan/selector.dart';
import '../quran/range_set.dart';
import 'material.dart';
import 'snapping.dart';

/// The pool of rotation [rule] in [state]: the material it cycles through.
RangeSet rotationPool(Rule rule, MaterialState state) =>
    switch (rule.selector) {
      EstablishedSelector() => state.established,
      AllMemorizedSelector() => state.memorized,
      FixedRangeSelector(:final ranges) => ranges.intersect(state.memorized),
      _ => throw ArgumentError('Not a rotation rule: ${rule.id}'),
    };

/// Where a rotation rule stands at the planning date.
final class CycleState {
  CycleState._({
    required this.cycle,
    required this.cycleStart,
    required this.order,
    required this.pointer,
    required this.revisionDays,
    required this.lastRevision,
    required this.firstRevision,
  });

  /// Cycle number, starting at 1.
  final int cycle;

  /// First day of the cycle (before any first-cycle adjustment).
  final LocalDate cycleStart;

  /// The cycle's material in revision order.
  final CycleOrder order;

  /// Index in [order] where the next task starts.
  final int pointer;

  /// Distinct days before the planning date with a revision for the rule in
  /// this cycle.
  final int revisionDays;

  /// Date of the rule's latest revision, if any.
  final LocalDate? lastRevision;

  /// Date of the rule's first revision, if any.
  final LocalDate? firstRevision;

  /// The next cycle, starting on [start] at the beginning of [pool] in
  /// mushaf order.
  CycleState next(LocalDate start, RangeSet pool, MaterialState state) =>
      CycleState._(
        cycle: cycle + 1,
        cycleStart: start,
        order: CycleOrder(pool.ranges, state.layout),
        pointer: 0,
        revisionDays: 0,
        lastRevision: lastRevision,
        firstRevision: firstRevision,
      );
}

/// Replays the `Revised` events of rotation [rule] over its [pool].
///
/// The first cycle's order puts weak imports from up to the rule's creation
/// and never revised outside this rule first, then the rest of the pool;
/// later cycles use mushaf order. A day's revisions count as one step
/// ending at the furthest of them; a day that does not end after the
/// previous one went back to the start and begins a new cycle. When the pointer reaches the pool end, a new cycle
/// begins on the planning date.
CycleState replayCycle(Rule rule, RangeSet pool, MaterialState state) {
  final front = _weakFront(rule, state).intersect(pool);
  final firstOrder = CycleOrder([
    ...front.ranges,
    ...pool.subtract(front).ranges,
  ], state.layout);
  CycleOrder? plain;
  CycleOrder plainOrder() => plain ??= CycleOrder(pool.ranges, state.layout);

  // A day's revisions for the rule form one step, whatever their order.
  final byDay = <LocalDate, List<Revised>>{};
  for (final e in state.sorted) {
    if (e is Revised && e.ruleId == rule.id) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }
  }
  int endOf(CycleOrder order, List<Revised> events) => events
      .map((e) => order.endIndexAfter(e.range))
      .reduce((a, b) => a > b ? a : b);

  var cycle = 1;
  var cycleStart = rule.createdAt;
  var order = firstOrder;
  var pointer = 0;
  var days = 0;
  for (final MapEntry(key: date, value: events) in byDay.entries) {
    var end = endOf(order, events);
    if (days > 0 && end <= pointer) {
      cycle++;
      cycleStart = date;
      order = plainOrder();
      days = 0;
      end = endOf(order, events);
    }
    pointer = end;
    days++;
  }
  final result = CycleState._(
    cycle: cycle,
    cycleStart: cycleStart,
    order: order,
    pointer: pointer,
    revisionDays: days,
    lastRevision: byDay.isEmpty ? null : byDay.keys.last,
    firstRevision: byDay.isEmpty ? null : byDay.keys.first,
  );
  return pointer < order.length ? result : result.next(state.date, pool, state);
}

/// Weak imports dated up to the rule's creation and not revised since,
/// except by [rule] itself.
///
/// Only events up to the creation day count, so nothing recorded during the
/// first cycle (the rule's own revisions, a later weak mark, other
/// revisions) reorders the cycle the rule is walking. A later weak mark
/// shows as due on the map until revised instead.
RangeSet _weakFront(Rule rule, MaterialState state) {
  var front = RangeSet.empty;
  for (final e in state.sorted) {
    if (e.date > rule.createdAt) break;
    if (e is! RangeEvent) continue;
    final range = RangeSet.single(e.range);
    front = switch (e) {
      Imported(strength: Strength.weak) => front.union(range),
      Revised(:final ruleId) when ruleId == rule.id => front,
      _ => front.subtract(range),
    };
  }
  return front;
}
