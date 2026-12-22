import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../plan/rule.dart';
import '../plan/selector.dart';
import '../quran/madani_layout.dart';
import '../quran/mushaf_layout.dart';
import '../quran/quran.dart';
import '../quran/range_set.dart';
import 'activity.dart';
import 'ayah_facts.dart';
import 'event_view.dart';
import 'material.dart';
import 'rotation.dart';
import 'rotation_cycle.dart';

/// State of a single ayah on the memorization map.
enum ItemState {
  /// Not memorized.
  notStarted,

  /// Memorized but not yet settled (recent, or never revised).
  consolidating,

  /// Settled but not revised for longer than its rotation cycle.
  due,

  /// Settled and recently revised.
  established,
}

/// State of a surah, juz or hizb on the memorization map.
enum UnitState {
  /// No ayah memorized.
  notStarted,

  /// Some but not all ayahs memorized.
  partial,

  /// All memorized; the most urgent ayah is consolidating.
  consolidating,

  /// All memorized; at least one ayah is due.
  due,

  /// All memorized and established.
  established,
}

/// Default number of days after which material not covered by any rotation
/// rule becomes due.
const int defaultDueAfterDays = 30;

/// Item states of every ayah at a date.
final class QuranStates {
  QuranStates._(this.date, this._states, this._layout);

  /// The date of the states.
  final LocalDate date;

  final List<ItemState> _states;
  final MushafLayout _layout;

  /// State of ayah [index].
  ItemState stateOf(int index) {
    Quran.checkIndex(index);
    return _states[index];
  }

  /// Aggregated state of unit [unit] of [division]: notStarted if no ayah is
  /// memorized, partial if some are, otherwise the most urgent member state
  /// (due, then consolidating, then established).
  UnitState unitState(QuranDivision division, int unit) {
    final range = _layout.unitRange(division, unit);
    var memorized = 0;
    var consolidating = false;
    var due = false;
    for (var a = range.start; a <= range.end; a++) {
      switch (_states[a]) {
        case ItemState.notStarted:
          continue;
        case ItemState.consolidating:
          consolidating = true;
        case ItemState.due:
          due = true;
        case ItemState.established:
          break;
      }
      memorized++;
    }
    if (memorized == 0) return UnitState.notStarted;
    if (memorized < range.length) return UnitState.partial;
    if (due) return UnitState.due;
    if (consolidating) return UnitState.consolidating;
    return UnitState.established;
  }

  /// Number of ayahs in each state.
  Map<ItemState, int> counts() {
    final counts = {for (final s in ItemState.values) s: 0};
    for (var a = 1; a <= Quran.ayahCount; a++) {
      counts[_states[a]] = counts[_states[a]]! + 1;
    }
    return counts;
  }
}

/// Derives the item state of every ayah at the end of [date].
///
/// An ayah is consolidating while a near rule's window selects it, or while
/// it was memorized (not imported) and never revised since. Otherwise it is
/// due if it was a weak import never revised, or if more days than its
/// rotation cycle length passed since it was last memorized, imported or
/// revised; else established.
QuranStates deriveStates(
  Plan plan,
  Iterable<Event> events,
  LocalDate date, {
  MushafLayout layout = madaniLayout,
  int hijriOffset = 0,
}) {
  final state = MaterialState(
    plan: plan,
    sorted: eventsUpTo(sortEvents(events), date),
    date: date,
    layout: layout,
  );
  final activity = Activity(plan, hijriOffset: hijriOffset);
  final facts = state.facts;

  // Cycle length of each rotation rule, with the ayahs its pool can hold.
  final rotations = [
    for (final rule in plan.rules)
      if (rule.kind == RuleKind.rotation)
        (
          rule: rule,
          length:
              cycleLengthDays(
                rule,
                layout.pageWeight(rotationPool(rule, state)),
                date,
                activity,
              ) ??
              defaultDueAfterDays,
        ),
  ];
  int dueAfter(int a) {
    int? best;
    for (final (:rule, :length) in rotations) {
      final covers = switch (rule.selector) {
        FixedRangeSelector(:final ranges) => ranges.contains(a),
        _ => true,
      };
      if (covers && (best == null || length < best)) best = length;
    }
    return best ?? defaultDueAfterDays;
  }

  final today = date.epochDay;
  final states = List.filled(Quran.ayahCount + 1, ItemState.notStarted);
  for (var a = 1; a <= Quran.ayahCount; a++) {
    if (!facts.isMemorized(a)) continue;
    if (state.consolidating.contains(a)) {
      states[a] = ItemState.consolidating;
    } else if ((facts.acquisitionOf(a) == Acquisition.importedWeak &&
            !facts.revisedSinceAcquired(a)) ||
        today - facts.lastTouched(a)! > dueAfter(a)) {
      states[a] = ItemState.due;
    } else {
      states[a] = ItemState.established;
    }
  }
  return QuranStates._(date, states, layout);
}

/// Everything memorized after all of [events].
RangeSet memorizedRanges(Iterable<Event> events) {
  final facts = AyahFacts(sortEvents(events));
  return facts.where(facts.isMemorized);
}

/// Whether [events] leave the whole Quran memorized.
bool wholeQuranMemorized(Iterable<Event> events) =>
    memorizedRanges(events).size == Quran.ayahCount;
