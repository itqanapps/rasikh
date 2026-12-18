import '../calendar/local_date.dart';
import '../log/event.dart';
import '../plan/plan.dart';
import '../plan/rule.dart';
import '../quran/mushaf_layout.dart';
import '../quran/range_set.dart';
import 'ayah_facts.dart';
import 'near_selection.dart';

/// What is memorized and how settled it is at a date, derived from a list of
/// sorted events (all of which are applied).
final class MaterialState {
  /// Derives the state for [plan] at [date] from [sorted] events.
  MaterialState({
    required this.plan,
    required this.sorted,
    required this.date,
    required this.layout,
  }) : facts = AyahFacts(sorted);

  /// The plan whose near rules define consolidation.
  final Plan plan;

  /// The events applied.
  final List<Event> sorted;

  /// The date of the state.
  final LocalDate date;

  /// Layout used for page amounts.
  final MushafLayout layout;

  /// Per-ayah facts.
  final AyahFacts facts;

  /// The memorized set `M`.
  late final RangeSet memorized = facts.where(facts.isMemorized);

  /// Memorized ayahs selected by any near rule's window (regardless of
  /// cadence).
  late final RangeSet nearWindow = RangeSet([
    for (final rule in plan.rules)
      if (rule.kind == RuleKind.near)
        ...nearSelection(rule.selector, sorted, date, layout).ranges,
  ]).intersect(memorized);

  /// Memorized ayahs that are not yet settled: in a near window, or
  /// memorized (not imported) and never revised since.
  late final RangeSet consolidating = nearWindow.union(
    facts.where(
      (a) =>
          facts.acquisitionOf(a) == Acquisition.memorized &&
          !facts.revisedSinceAcquired(a),
    ),
  );

  /// Memorized ayahs that are no longer consolidating.
  late final RangeSet established = memorized.subtract(consolidating);
}
