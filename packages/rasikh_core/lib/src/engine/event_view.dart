import '../calendar/local_date.dart';
import '../log/event.dart';

/// Events sorted by (date, createdAt); ties keep their input order.
List<Event> sortEvents(Iterable<Event> events) {
  final indexed = events.indexed.toList()
    ..sort((a, b) {
      final c = Event.compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final (_, e) in indexed) e];
}

/// Events (sorted) that the plan for [date] is computed from.
///
/// Progress (`Memorized`, `Revised`, `Skipped`) counts only before [date],
/// so a day's suggestions stay the same while the user completes them.
/// Changes to what is memorized (`Imported`, `Unmarked`) count up to and
/// including [date], so material entered today is planned today.
List<Event> planningEvents(List<Event> sorted, LocalDate date) => [
  for (final e in sorted)
    if (switch (e) {
      Imported() || Unmarked() => e.date <= date,
      Memorized() || Revised() || Skipped() => e.date < date,
    })
      e,
];

/// Events (sorted) dated on or before [date]: the state of things at the
/// end of that day.
List<Event> eventsUpTo(List<Event> sorted, LocalDate date) => [
  for (final e in sorted)
    if (e.date <= date) e,
];
