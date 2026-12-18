import '../log/event.dart';
import '../plan/plan.dart';
import '../quran/quran.dart';
import '../quran/range_set.dart';
import 'day_plan.dart';
import 'material.dart';

/// Builds the new-memorization suggestion from the planning [state].
Task? planNewMemorization(NewTrack track, MaterialState state) {
  final memorized = state.memorized;
  final layout = state.layout;
  final start = newMemorizationCursor(state);
  if (start == null) return null;

  // The suggestion stops before material that is already memorized.
  final nextMemorized = memorized.firstAtOrAfter(start);
  final limit = nextMemorized == null ? Quran.ayahCount : nextMemorized - 1;

  var end = switch (track.unit) {
    AmountUnit.ayahs => start + track.value - 1,
    AmountUnit.pages =>
      layout
          .pageRange(
            (layout.pageOf(start) + track.value - 1).clamp(1, layout.pageCount),
          )
          .end,
  };
  if (track.unit == AmountUnit.ayahs) {
    final surahEnd = Quran.surah(Quran.surahOf(start)).range.end;
    if (end > surahEnd) end = surahEnd;
  }
  if (end > limit) end = limit;

  final ranges = RangeSet.of(start, end);
  return Task(
    track: Track.newMemorization,
    ruleIds: const [],
    ranges: ranges,
    pages: layout.pageWeight(ranges),
    info: NewTaskInfo(unit: track.unit, target: track.value),
  );
}

/// The first ayah of the next new-memorization suggestion, or null if
/// everything is memorized.
///
/// It follows the end of the most recent `Memorized` event, skipping
/// memorized material and wrapping to the start of the Quran; with no
/// `Memorized` event it is the first unmemorized ayah at or after the
/// track's `startAt` (or from the start of the Quran).
int? newMemorizationCursor(MaterialState state) {
  final unmemorized = RangeSet.single(Quran.all).subtract(state.memorized);
  if (unmemorized.isEmpty) return null;
  Memorized? latest;
  for (final e in state.sorted) {
    if (e is Memorized) latest = e;
  }
  final after = latest == null
      ? (state.plan.newTrack.startAt ?? 1)
      : latest.range.end + 1;
  return (after <= Quran.ayahCount
          ? unmemorized.firstAtOrAfter(after)
          : null) ??
      unmemorized.first;
}
