import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'fixtures.dart';
import 'test_db.dart';

void main() {
  late EventsRepository repo;

  setUp(() => repo = EventsRepository(memoryDatabase()));

  test('starts empty', () async {
    expect(await repo.all(), isEmpty);
  });

  test('every event type round-trips, read in log order', () async {
    final events = sampleEvents();
    await repo.addAll(events);
    expect(eventsJson(await repo.all()), sortedJson(events));
  });

  test('add appends one event', () async {
    final event = sampleEvents().first;
    await repo.add(event);
    final all = await repo.all();
    expect(all.single, isA<Revised>());
    expect(all.single.toJson(), event.toJson());
  });

  test('edit replaces an event by id', () async {
    await repo.addAll(sampleEvents());
    final edited = Memorized(
      id: 'm1',
      date: LocalDate(2026, 12, 2),
      createdAt: DateTime.utc(2026, 12, 2, 7),
      range: const AyahRange(1, 3),
    );
    await repo.edit(edited);
    final stored = (await repo.all()).firstWhere((e) => e.id == 'm1');
    expect(stored.toJson(), edited.toJson());
  });

  test('edit of an unknown id throws', () async {
    expect(repo.edit(sampleEvents().first), throwsStateError);
  });

  test('delete removes an event', () async {
    await repo.addAll(sampleEvents());
    await repo.delete('r1');
    final ids = [for (final e in await repo.all()) e.id];
    expect(ids, isNot(contains('r1')));
    expect(ids, hasLength(5));
  });

  test('replaceAll swaps the whole log', () async {
    await repo.addAll(sampleEvents());
    final replacement = sampleEvents().take(2).toList();
    await repo.replaceAll(replacement);
    expect(eventsJson(await repo.all()), sortedJson(replacement));
  });

  test('duplicate ids are rejected atomically', () async {
    final events = sampleEvents();
    await expectLater(
      repo.addAll([...events, events.first]),
      throwsA(anything),
    );
    expect(await repo.all(), isEmpty);
  });

  test('watchAll emits on change', () async {
    final events = sampleEvents();
    expect(repo.watchAll().map((list) => list.length), emitsInOrder([0, 1, 0]));
    await Future<void>.delayed(Duration.zero);
    await repo.add(events.first);
    await Future<void>.delayed(Duration.zero);
    await repo.delete(events.first.id);
  });

  test('stores range bounds and extras in their columns', () {
    final row = EventsRepository.toRow(sampleEvents().first);
    expect(row.start.value, 5);
    expect(row.end.value, 9);
    expect(row.data.value, '{"ruleId":"p1.near"}');
  });
}
