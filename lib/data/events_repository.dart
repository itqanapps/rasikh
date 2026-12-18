import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'database.dart';

/// Reads and writes the event log.
class EventsRepository {
  /// Creates the repository on [db].
  EventsRepository(this._db);

  final AppDatabase _db;

  /// All events in log order (date, then creation time), updated on change.
  Stream<List<Event>> watchAll() => _ordered().watch().map(_toEvents);

  /// All events in log order.
  Future<List<Event>> all() async => _toEvents(await _ordered().get());

  /// Appends [event].
  Future<void> add(Event event) => addAll([event]);

  /// Appends [events] in one transaction (e.g. one per range of a task).
  Future<void> addAll(Iterable<Event> events) => _db.batch(
    (b) => b.insertAll(_db.events, [for (final e in events) toRow(e)]),
  );

  /// Replaces the event with the same id as [event].
  Future<void> edit(Event event) async {
    final updated = await _db.update(_db.events).replace(toRow(event));
    if (!updated) throw StateError('No event with id ${event.id}');
  }

  /// Deletes the event with [id], if any.
  Future<void> delete(String id) =>
      (_db.delete(_db.events)..where((t) => t.id.equals(id))).go();

  /// Replaces the whole log with [events] in one transaction.
  Future<void> replaceAll(Iterable<Event> events) => _db.transaction(() async {
    await _db.delete(_db.events).go();
    await addAll(events);
  });

  SimpleSelectStatement<$EventsTable, EventRow> _ordered() =>
      _db.select(_db.events)..orderBy([
        (t) => OrderingTerm(expression: t.date),
        (t) => OrderingTerm(expression: t.createdAt),
      ]);

  static List<Event> _toEvents(List<EventRow> rows) => [
    for (final row in rows) fromRow(row),
  ];

  /// Columns that are stored outside the `data` JSON.
  static const _columnKeys = {
    'type',
    'id',
    'date',
    'createdAt',
    'start',
    'end',
  };

  /// Maps an event to its row.
  static EventsCompanion toRow(Event event) {
    final json = event.toJson();
    return EventsCompanion.insert(
      id: event.id,
      type: event.type,
      start: Value(json['start'] as int?),
      end: Value(json['end'] as int?),
      date: event.date.toIso(),
      createdAt: event.createdAt.toUtc(),
      data: jsonEncode({
        for (final entry in json.entries)
          if (!_columnKeys.contains(entry.key)) entry.key: entry.value,
      }),
    );
  }

  /// Maps a row back to its event; throws a [FormatException] if invalid.
  static Event fromRow(EventRow row) => Event.fromJson({
    ...(jsonDecode(row.data) as Map).cast<String, Object?>(),
    'type': row.type,
    'id': row.id,
    'date': row.date,
    'createdAt': row.createdAt.toUtc().toIso8601String(),
    'start': ?row.start,
    'end': ?row.end,
  });
}
