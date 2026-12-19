import 'package:rasikh_core/rasikh_core.dart';

/// What the history list shows.
enum HistoryFilter { all, memorized, near, far, imported, other }

/// Whether a revision with [ruleId] counts as near revision in [plan]
/// (free revisions do; unknown rule ids are far).
bool isNearRevision(Plan? plan, String? ruleId) {
  if (ruleId == null) return true;
  for (final rule in plan?.rules ?? const <Rule>[]) {
    if (rule.id == ruleId) return rule.kind == RuleKind.near;
  }
  return false;
}

bool _fromMap(Revised e) => e.source == RevisionSource.map;

/// Whether [e] passes [filter].
bool matchesFilter(Event e, HistoryFilter filter, Plan? plan) =>
    switch (filter) {
      HistoryFilter.all => true,
      HistoryFilter.memorized => e is Memorized,
      HistoryFilter.near =>
        e is Revised && !_fromMap(e) && isNearRevision(plan, e.ruleId),
      HistoryFilter.far =>
        e is Revised && !_fromMap(e) && !isNearRevision(plan, e.ruleId),
      HistoryFilter.imported => e is Imported,
      // Free revisions from the map belong to no track.
      HistoryFilter.other =>
        e is Unmarked || e is Skipped || (e is Revised && _fromMap(e)),
    };

/// The events passing [filter], grouped by day, newest day first (events
/// of a day keep their recorded order).
List<(LocalDate, List<Event>)> groupHistory(
  List<Event> events,
  HistoryFilter filter,
  Plan? plan,
) {
  final byDay = <LocalDate, List<Event>>{};
  for (final e in events) {
    if (matchesFilter(e, filter, plan)) (byDay[e.date] ??= []).add(e);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final d in days) (d, byDay[d]!)];
}
