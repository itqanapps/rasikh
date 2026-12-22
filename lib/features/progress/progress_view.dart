import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/providers.dart';

/// What is known about one unit (surah, juz or hizb) of the map.
class UnitInfo {
  const UnitInfo({
    required this.range,
    required this.state,
    required this.memorized,
    this.memorizedEstablished = false,
    this.lastMemorized,
    this.lastRevised,
    this.nextPlanned,
  });

  final AyahRange range;
  final UnitState state;

  /// The memorized part of [range].
  final RangeSet memorized;

  /// Whether the memorized part is not empty and all of it is established
  /// («راسخ»), so it can be marked as needing revision.
  final bool memorizedEstablished;

  /// Latest day material of the unit was memorized or marked as known.
  final LocalDate? lastMemorized;

  /// Latest day material of the unit was revised.
  final LocalDate? lastRevised;

  /// First upcoming day with a task on the unit, within the projection.
  final LocalDate? nextPlanned;

  bool get fullyMemorized => memorized.size == range.length;
}

/// Pages revised and memorized in one week.
class WeekActivity {
  const WeekActivity(this.start, {this.newPages = 0, this.revisedPages = 0});

  /// First day of the week.
  final LocalDate start;
  final double newPages;
  final double revisedPages;

  double get total => newPages + revisedPages;
}

/// Map states and stats for the Progress tab, derived by the engine from
/// the active plan and the event log.
class ProgressView {
  ProgressView({
    required this.today,
    required Plan? plan,
    required List<Event> events,
    this.hijriOffset = 0,
    this.weekStart = DateTime.sunday,
    this.layout = madaniLayout,
  }) : plan = plan ?? Plan(id: '', name: '', createdAt: today),
       hasPlan = plan != null,
       events = List.unmodifiable(events);

  final LocalDate today;

  /// The active plan, or an empty one when none is set up.
  final Plan plan;
  final bool hasPlan;
  final List<Event> events;
  final int hijriOffset;

  /// First day of the week (ISO weekday).
  final int weekStart;
  final MushafLayout layout;

  /// How many days ahead "next planned" looks.
  static const projectionDays = 30;

  late final QuranStates states = deriveStates(
    plan,
    events,
    today,
    layout: layout,
    hijriOffset: hijriOffset,
  );

  /// Pages in each item state (not started included).
  late final Map<ItemState, double> pagesByState = () {
    final pages = {for (final s in ItemState.values) s: 0.0};
    for (var a = 1; a <= Quran.ayahCount; a++) {
      final s = states.stateOf(a);
      pages[s] = pages[s]! + layout.ayahWeight(a);
    }
    return pages;
  }();

  late final Map<ItemState, int> _counts = states.counts();

  /// Number of memorized ayahs.
  int get memorizedAyahs => Quran.ayahCount - _counts[ItemState.notStarted]!;

  /// Memorized amount in pages: the summed weights of memorized ayahs, so
  /// it is exactly 0 when nothing is memorized.
  late final double memorizedPages = () {
    var total = 0.0;
    for (final MapEntry(:key, :value) in pagesByState.entries) {
      if (key != ItemState.notStarted) total += value;
    }
    return total;
  }();

  /// Memorized share of the mushaf, 0..1.
  double get memorizedShare => memorizedPages / layout.pageCount;

  /// Memorized amount in juz (a juz is a thirtieth of the mushaf).
  double get juzEquivalent => memorizedShare * 30;

  double pagesIn(ItemState state) => pagesByState[state]!;

  /// The memorized set.
  late final RangeSet memorized = RangeSet([
    for (var a = 1; a <= Quran.ayahCount; a++)
      if (states.stateOf(a) != ItemState.notStarted) AyahRange.single(a),
  ]);

  UnitState unitState(QuranDivision division, int unit) =>
      states.unitState(division, unit);

  late final List<DayPlan> _projection = hasPlan
      ? projectDays(
          plan,
          events,
          today,
          projectionDays,
          layout: layout,
          hijriOffset: hijriOffset,
        )
      : const [];

  /// Details of [unit] of [division] for the cell sheet.
  UnitInfo unitInfo(QuranDivision division, int unit) {
    final range = layout.unitRange(division, unit);
    LocalDate? lastMemorized;
    LocalDate? lastRevised;
    LocalDate? latest(LocalDate? a, LocalDate b) => a == null || b > a ? b : a;
    // Memorized so far while replaying, to tell a strength mark on known
    // material («يحتاج مراجعة») from memorizing it.
    var known = RangeSet.empty;
    for (final e in [...events]..sort(Event.compare)) {
      if (e is! RangeEvent || e.date > today) continue;
      final eventSet = RangeSet.single(e.range);
      final remark = e is Imported && eventSet.subtract(known).isEmpty;
      known = e is Unmarked
          ? known.subtract(eventSet)
          : e is Revised
          ? known
          : known.union(eventSet);
      if (e.range.intersect(range) == null) continue;
      switch (e) {
        case Imported() when remark:
          break;
        case Memorized() || Imported():
          lastMemorized = latest(lastMemorized, e.date);
        case Revised():
          lastRevised = latest(lastRevised, e.date);
        case Unmarked():
          break;
      }
    }
    final unitSet = RangeSet([range]);
    LocalDate? next;
    for (final day in _projection) {
      if (day.tasks.any((t) => t.ranges.intersect(unitSet).isNotEmpty)) {
        next = day.date;
        break;
      }
    }
    final memorizedPart = memorized.intersect(unitSet);
    return UnitInfo(
      range: range,
      state: unitState(division, unit),
      memorized: memorizedPart,
      memorizedEstablished:
          memorizedPart.isNotEmpty &&
          memorizedPart.ranges.every((r) {
            for (var a = r.start; a <= r.end; a++) {
              if (states.stateOf(a) != ItemState.established) return false;
            }
            return true;
          }),
      // A mark of "not memorized" clears the dates shown for the unit.
      lastMemorized: memorizedPart.isEmpty ? null : lastMemorized,
      lastRevised: memorizedPart.isEmpty ? null : lastRevised,
      nextPlanned: next,
    );
  }

  /// Pages memorized and revised in each of the last [count] weeks, oldest
  /// first; the last one is the current week.
  List<WeekActivity> recentWeeks({int count = 8}) {
    final offset = (today.weekday - weekStart) % 7;
    final thisWeek = today.addDays(-offset);
    final first = thisWeek.addDays(-7 * (count - 1));
    final newPages = List.filled(count, 0.0);
    final revised = List.filled(count, 0.0);
    for (final e in events) {
      if (e.date < first || e.date > today) continue;
      final i = e.date.difference(first) ~/ 7;
      switch (e) {
        case Memorized(:final range):
          newPages[i] += layout.rangePageWeight(range);
        case Revised(:final range):
          revised[i] += layout.rangePageWeight(range);
        default:
          break;
      }
    }
    return [
      for (var i = 0; i < count; i++)
        WeekActivity(
          first.addDays(7 * i),
          newPages: newPages[i],
          revisedPages: revised[i],
        ),
    ];
  }

  /// When the whole mushaf would be memorized at the plan's daily amount,
  /// counting only days without any rest. Null when new memorization is off
  /// or the estimate is more than a century away.
  LocalDate? estimatedCompletion() {
    final track = plan.newTrack;
    if (!hasPlan || !track.enabled) return null;
    final remaining = switch (track.unit) {
      AmountUnit.ayahs => (Quran.ayahCount - memorizedAyahs).toDouble(),
      AmountUnit.pages => layout.pageCount - memorizedPages,
    };
    if (remaining <= 0.001) return today;
    var days = (remaining / track.value).ceil();
    final activity = Activity(plan, hijriOffset: hijriOffset);
    for (var i = 0; i < 36525; i++) {
      final date = today.addDays(i);
      if (activity.restScope(date) != null) continue;
      if (--days == 0) return date;
    }
    return null;
  }
}

/// The Progress tab data, recomputed when the plan, the events or the date
/// change.
final progressViewProvider = Provider<AsyncValue<ProgressView>>((ref) {
  final plan = ref.watch(activePlanProvider);
  final events = ref.watch(eventsProvider);
  if (plan.hasError) return AsyncError(plan.error!, plan.stackTrace!);
  if (events.hasError) return AsyncError(events.error!, events.stackTrace!);
  if (!plan.hasValue || !events.hasValue) return const AsyncLoading();
  final settings = ref.watch(settingsProvider);
  return AsyncData(
    ProgressView(
      today: ref.watch(todayProvider),
      plan: plan.value,
      events: events.value!,
      hijriOffset: settings.hijriOffset,
      weekStart: settings.weekStart,
    ),
  );
});
