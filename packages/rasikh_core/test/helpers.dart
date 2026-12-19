import 'package:rasikh_core/rasikh_core.dart';

/// Parses an ISO date.
LocalDate d(String iso) => LocalDate.parse(iso);

/// Global index of surah:ayah.
int idx(int surah, int ayah) => AyahRef(surah, ayah).index;

/// Range from s1:a1 to s2:a2.
AyahRange span(int s1, int a1, int s2, int a2) =>
    AyahRange(idx(s1, a1), idx(s2, a2));

/// Whole surah [n].
AyahRange surah(int n) => Quran.surah(n).range;

/// Ayah range of juz [from]..[to].
AyahRange juz(int from, [int? to]) => AyahRange(
  madaniLayout.unitRange(QuranDivision.juz, from).start,
  madaniLayout.unitRange(QuranDivision.juz, to ?? from).end,
);

/// Ayah range of pages [from]..[to].
AyahRange pages(int from, [int? to]) => AyahRange(
  madaniLayout.pageRange(from).start,
  madaniLayout.pageRange(to ?? from).end,
);

/// A growing event log with increasing creation times.
final class Log {
  final List<Event> events = [];
  var _serial = 0;

  DateTime _next() => DateTime.utc(2020).add(Duration(seconds: _serial++));
  String _id() => 'e$_serial';

  void memorized(LocalDate date, AyahRange range) => events.add(
    Memorized(id: _id(), date: date, createdAt: _next(), range: range),
  );

  void revised(
    LocalDate date,
    AyahRange range, {
    String? ruleId,
    RevisionSource source = RevisionSource.task,
  }) => events.add(
    Revised(
      id: _id(),
      date: date,
      createdAt: _next(),
      range: range,
      ruleId: ruleId,
      source: source,
    ),
  );

  void imported(
    LocalDate date,
    AyahRange range, {
    Strength strength = Strength.solid,
  }) => events.add(
    Imported(
      id: _id(),
      date: date,
      createdAt: _next(),
      range: range,
      strength: strength,
    ),
  );

  void unmarked(LocalDate date, AyahRange range) => events.add(
    Unmarked(id: _id(), date: date, createdAt: _next(), range: range),
  );

  void skipped(LocalDate date, Track track, {String? ruleId}) => events.add(
    Skipped(
      id: _id(),
      date: date,
      createdAt: _next(),
      track: track,
      ruleId: ruleId,
    ),
  );

  /// Records [task] as done exactly as suggested on [date].
  void complete(LocalDate date, Task task) {
    for (final range in task.ranges.ranges) {
      switch (task.track) {
        case Track.newMemorization:
          memorized(date, range);
        case Track.near:
          revised(date, range);
        case Track.far:
          revised(date, range, ruleId: task.ruleIds.single);
      }
    }
  }

  /// Builds the plan for every day from [from] for [days] days. On each day
  /// the tasks for which [doTask] returns true (default: all) are recorded
  /// as done. Returns the day plans in order.
  List<DayPlan> run(
    Plan plan,
    LocalDate from,
    int days, {
    bool Function(LocalDate date, Task task)? doTask,
    int hijriOffset = 0,
  }) {
    final result = <DayPlan>[];
    for (var i = 0; i < days; i++) {
      final date = from.addDays(i);
      final day = buildDayPlan(plan, events, date, hijriOffset: hijriOffset);
      result.add(day);
      for (final task in day.tasks) {
        if (doTask?.call(date, task) ?? true) complete(date, task);
      }
    }
    return result;
  }
}

/// The far task of [rule] in [day], if any.
Task? farTask(DayPlan day, [String? ruleId]) {
  for (final t in day.tasks) {
    if (t.track == Track.far &&
        (ruleId == null || t.ruleIds.contains(ruleId))) {
      return t;
    }
  }
  return null;
}

/// A rotation rule.
Rule rotation(
  String id,
  Sizing sizing, {
  Selector selector = const AllMemorizedSelector(),
  Cadence cadence = const DailyCadence(),
  required LocalDate createdAt,
}) => Rule(
  id: id,
  selector: selector,
  cadence: cadence,
  sizing: sizing,
  createdAt: createdAt,
);

/// A near rule.
Rule near(
  String id,
  Selector selector, {
  Cadence cadence = const DailyCadence(),
  required LocalDate createdAt,
}) => Rule(id: id, selector: selector, cadence: cadence, createdAt: createdAt);
