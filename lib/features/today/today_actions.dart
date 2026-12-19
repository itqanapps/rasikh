import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../data/events_repository.dart';
import '../../data/ids.dart';
import '../../data/plan_repository.dart';
import '../../data/providers.dart';
import 'today_view.dart';

final todayActionsProvider = Provider(
  (ref) => TodayActions(
    ref.watch(eventsRepositoryProvider),
    ref.watch(planRepositoryProvider),
  ),
);

/// What the user can do on the Today tab, written to the event log and the
/// plan.
class TodayActions {
  TodayActions(this._events, this._plans);

  final EventsRepository _events;
  final PlanRepository _plans;

  /// Records [task] as done on [date]: one event per range, either the
  /// task's own ranges or the [actual] ones the user entered.
  Future<void> complete(Task task, LocalDate date, {RangeSet? actual}) {
    final ranges = (actual ?? task.ranges).ranges;
    final now = DateTime.now().toUtc();
    return _events.addAll([
      for (final (i, range) in ranges.indexed)
        _progressEvent(
          task,
          id: newId(),
          date: date,
          createdAt: now.add(Duration(microseconds: i)),
          range: range,
        ),
    ]);
  }

  static Event _progressEvent(
    Task task, {
    required String id,
    required LocalDate date,
    required DateTime createdAt,
    required AyahRange range,
  }) => switch (task.track) {
    Track.newMemorization => Memorized(
      id: id,
      date: date,
      createdAt: createdAt,
      range: range,
    ),
    // Near revisions are recorded without a rule id.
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
  };

  /// Removes what was recorded for [task] today.
  Future<void> undoComplete(TodayTask task) async {
    for (final e in task.recorded) {
      await _events.delete(e.id);
    }
  }

  /// "Not today" for [task]: the whole track, or one rule for far revision.
  Future<void> skip(Task task, LocalDate date) => _events.add(
    Skipped(
      id: newId(),
      date: date,
      createdAt: DateTime.now().toUtc(),
      track: task.track,
      ruleId: task.track == Track.far ? task.ruleIds.single : null,
    ),
  );

  /// Undoes a "not today".
  Future<void> unskip(Skipped skipped) => _events.delete(skipped.id);

  /// Makes [date] a rest day with [scope], replacing any one-off rest
  /// already set for that date.
  Future<void> setRest(Plan plan, LocalDate date, RestScope scope) =>
      _plans.save(
        plan.copyWith(
          restDays: [
            ..._withoutDate(plan, date),
            RestDay(id: newId(), kind: DateRest(date), scope: scope),
          ],
        ),
      );

  /// Removes the one-off rest set for [date].
  Future<void> clearRest(Plan plan, LocalDate date) =>
      _plans.save(plan.copyWith(restDays: _withoutDate(plan, date)));

  static List<RestDay> _withoutDate(Plan plan, LocalDate date) => [
    for (final r in plan.restDays)
      if (r.kind != DateRest(date)) r,
  ];

  /// Records free progress on [date]: memorized ([memorized] true) or
  /// revised.
  Future<void> log(LocalDate date, AyahRange range, {required bool memorized}) {
    final id = newId();
    final now = DateTime.now().toUtc();
    return _events.add(
      memorized
          ? Memorized(id: id, date: date, createdAt: now, range: range)
          : Revised(id: id, date: date, createdAt: now, range: range),
    );
  }

  /// Changes the range of a recorded event.
  Future<void> editRange(RangeEvent e, AyahRange range) =>
      _events.edit(withRange(e, range));

  /// Moves a recorded event to another [date].
  Future<void> editDate(Event e, LocalDate date) =>
      _events.edit(withDate(e, date));

  Future<void> delete(Event e) => _events.delete(e.id);

  /// Puts back a deleted event.
  Future<void> restore(Event e) => _events.add(e);

  /// A copy of [e] covering [range].
  static RangeEvent withRange(RangeEvent e, AyahRange range) => switch (e) {
    Memorized() => Memorized(
      id: e.id,
      date: e.date,
      createdAt: e.createdAt,
      range: range,
    ),
    Revised() => Revised(
      id: e.id,
      date: e.date,
      createdAt: e.createdAt,
      range: range,
      ruleId: e.ruleId,
      source: e.source,
    ),
    Imported() => Imported(
      id: e.id,
      date: e.date,
      createdAt: e.createdAt,
      range: range,
      strength: e.strength,
    ),
    Unmarked() => Unmarked(
      id: e.id,
      date: e.date,
      createdAt: e.createdAt,
      range: range,
    ),
  };

  /// A copy of [e] on [date].
  static Event withDate(Event e, LocalDate date) => switch (e) {
    Memorized() => Memorized(
      id: e.id,
      date: date,
      createdAt: e.createdAt,
      range: e.range,
    ),
    Revised() => Revised(
      id: e.id,
      date: date,
      createdAt: e.createdAt,
      range: e.range,
      ruleId: e.ruleId,
      source: e.source,
    ),
    Imported() => Imported(
      id: e.id,
      date: date,
      createdAt: e.createdAt,
      range: e.range,
      strength: e.strength,
    ),
    Unmarked() => Unmarked(
      id: e.id,
      date: date,
      createdAt: e.createdAt,
      range: e.range,
    ),
    Skipped() => Skipped(
      id: e.id,
      date: date,
      createdAt: e.createdAt,
      track: e.track,
      ruleId: e.ruleId,
    ),
  };
}
