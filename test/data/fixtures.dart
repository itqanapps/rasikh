import 'package:rasikh_core/rasikh_core.dart';

final _t0 = DateTime.utc(2026, 12, 1, 6, 30, 0, 123, 456);

/// One event of every type, out of log order.
List<Event> sampleEvents() => [
  Revised(
    id: 'r1',
    date: LocalDate(2026, 12, 3),
    createdAt: _t0.add(const Duration(days: 2)),
    range: const AyahRange(5, 9),
    ruleId: 'p1.near',
  ),
  Imported(
    id: 'i1',
    date: LocalDate(2026, 12, 1),
    createdAt: _t0,
    range: const AyahRange(5000, 6236),
    strength: Strength.weak,
  ),
  Memorized(
    id: 'm1',
    date: LocalDate(2026, 12, 2),
    createdAt: _t0.add(const Duration(days: 1)),
    range: const AyahRange(1, 7),
  ),
  Revised(
    id: 'r2',
    date: LocalDate(2026, 12, 3),
    createdAt: _t0.add(const Duration(days: 2, minutes: 1)),
    range: const AyahRange(8, 20),
  ),
  Skipped(
    id: 's1',
    date: LocalDate(2026, 12, 4),
    createdAt: _t0.add(const Duration(days: 3)),
    track: Track.far,
    ruleId: 'p1.rotation',
  ),
  Unmarked(
    id: 'u1',
    date: LocalDate(2026, 12, 4),
    createdAt: _t0.add(const Duration(days: 3, hours: 1)),
    range: const AyahRange(6000, 6010),
  ),
];

/// JSON of [events], for comparisons.
List<Map<String, Object?>> eventsJson(Iterable<Event> events) => [
  for (final e in events) e.toJson(),
];

/// JSON of [events] in log order.
List<Map<String, Object?>> sortedJson(Iterable<Event> events) =>
    eventsJson(events.toList()..sort(Event.compare));

/// A starter plan.
Plan samplePlan({String id = 'p1', String name = 'Starter'}) => PlanPreset
    .starter
    .build(id: id, name: name, createdAt: LocalDate(2026, 12, 1));
