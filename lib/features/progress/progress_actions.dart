import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../data/events_repository.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';

final progressActionsProvider = Provider(
  (ref) => ProgressActions(ref.watch(eventsRepositoryProvider)),
);

/// How well material marked as memorized from the map is known.
enum MemorizedAs {
  /// Memorized now (`Memorized`): consolidating, in near revision.
  justMemorized,

  /// Known well (`Imported`, solid): straight to far revision.
  solid,

  /// Known but needing revision (`Imported`, weak): due until revised.
  weak,
}

/// Changes made from the memorization map. Each returns the events it
/// added so the change can be undone.
class ProgressActions {
  ProgressActions(this._events);

  final EventsRepository _events;

  /// Marks the not yet memorized parts of a unit as memorized, as well
  /// [known] as the user chose.
  Future<List<Event>> markMemorized(
    AyahRange unit,
    RangeSet memorized,
    LocalDate date, {
    MemorizedAs known = MemorizedAs.justMemorized,
  }) => _add([
    for (final r in RangeSet([unit]).subtract(memorized).ranges)
      (id, at) => switch (known) {
        MemorizedAs.justMemorized => Memorized(
          id: id,
          date: date,
          createdAt: at,
          range: r,
        ),
        MemorizedAs.solid || MemorizedAs.weak => Imported(
          id: id,
          date: date,
          createdAt: at,
          range: r,
          strength: known == MemorizedAs.solid ? Strength.solid : Strength.weak,
        ),
      },
  ]);

  /// Marks memorized material as needing revision (`Imported`, weak): it
  /// is due until it is next revised.
  Future<List<Event>> markNeedsRevision(RangeSet memorized, LocalDate date) =>
      _add([
        for (final r in memorized.ranges)
          (id, at) => Imported(
            id: id,
            date: date,
            createdAt: at,
            range: r,
            strength: Strength.weak,
          ),
      ]);

  /// Marks [ranges] as known well (`Imported`, solid), e.g. from the
  /// Progress empty state.
  Future<List<Event>> markKnown(RangeSet ranges, LocalDate date) => _add([
    for (final r in ranges.ranges)
      (id, at) => Imported(
        id: id,
        date: date,
        createdAt: at,
        range: r,
        strength: Strength.solid,
      ),
  ]);

  /// Marks a unit as not memorized (`Unmarked`).
  Future<List<Event>> markNotMemorized(AyahRange unit, LocalDate date) => _add([
    (id, at) => Unmarked(id: id, date: date, createdAt: at, range: unit),
  ]);

  /// Records a free revision of the memorized parts of a unit. It counts
  /// for the map's states but does not complete any task on Today.
  Future<List<Event>> markRevised(RangeSet memorized, LocalDate date) => _add([
    for (final r in memorized.ranges)
      (id, at) => Revised(
        id: id,
        date: date,
        createdAt: at,
        range: r,
        source: RevisionSource.map,
      ),
  ]);

  /// Removes events added by one of the actions above.
  Future<void> undo(List<Event> added) async {
    for (final e in added) {
      await _events.delete(e.id);
    }
  }

  Future<List<Event>> _add(
    List<Event Function(String id, DateTime at)> builders,
  ) async {
    final now = DateTime.now().toUtc();
    final events = [
      for (final (i, build) in builders.indexed)
        build(newId(), now.add(Duration(microseconds: i))),
    ];
    await _events.addAll(events);
    return events;
  }
}
