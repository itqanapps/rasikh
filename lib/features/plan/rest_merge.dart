import 'package:rasikh_core/rasikh_core.dart';

/// Brings one-off rest days (`DateRest`) that changed in [active] since the
/// draft started from [base] into [draft], e.g. "rest today" tapped on Today
/// while the plan was being edited.
///
/// Per date: if the draft left it as it was in [base], the active plan's
/// version wins (added, new scope or removed); if the draft changed it, the
/// draft wins. Recurring rest days and everything else stay as in [draft].
/// Returns [draft] unchanged when [active] is another plan than [base].
Plan mergeDateRests({
  required Plan base,
  required Plan active,
  required Plan draft,
}) {
  if (active.id != base.id) return draft;
  final b = _byDate(base), a = _byDate(active), d = _byDate(draft);
  final changes = <LocalDate, RestDay?>{
    for (final date in {...b.keys, ...a.keys})
      if (a[date]?.scope != b[date]?.scope && d[date]?.scope == b[date]?.scope)
        date: a[date],
  };
  if (changes.isEmpty) return draft;
  return draft.copyWith(
    restDays: [
      for (final r in draft.restDays)
        if (r.kind case DateRest(:final date) when changes.containsKey(date))
          ?changes[date]
        else
          r,
      for (final MapEntry(key: date, value: r) in changes.entries)
        if (r != null && !d.containsKey(date)) r,
    ],
  );
}

Map<LocalDate, RestDay> _byDate(Plan plan) => {
  for (final r in plan.restDays)
    if (r.kind case DateRest(:final date)) date: r,
};
