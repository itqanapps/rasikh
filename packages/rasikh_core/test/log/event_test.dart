import 'dart:convert';

import 'package:rasikh_core/rasikh_core.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final at = DateTime.utc(2026, 12, 19, 8, 30);
  final events = <Event>[
    Memorized(id: 'a', date: d('2026-12-19'), createdAt: at, range: surah(1)),
    Revised(
      id: 'b',
      date: d('2026-12-19'),
      createdAt: at,
      range: surah(112),
      ruleId: 'r1',
    ),
    Revised(id: 'c', date: d('2026-12-19'), createdAt: at, range: surah(113)),
    Revised(
      id: 'h',
      date: d('2026-12-19'),
      createdAt: at,
      range: surah(114),
      source: RevisionSource.map,
    ),
    Imported(
      id: 'd',
      date: d('2026-12-18'),
      createdAt: at,
      range: juz(30),
      strength: Strength.weak,
    ),
    Unmarked(id: 'e', date: d('2026-12-19'), createdAt: at, range: surah(78)),
    Skipped(
      id: 'f',
      date: d('2026-12-19'),
      createdAt: at,
      track: Track.newMemorization,
    ),
    Skipped(
      id: 'g',
      date: d('2026-12-19'),
      createdAt: at,
      track: Track.far,
      ruleId: 'r1',
    ),
  ];

  test('every event type round-trips through JSON', () {
    for (final e in events) {
      final json = jsonDecode(jsonEncode(e.toJson())) as Map<String, Object?>;
      final back = Event.fromJson(json);
      expect(back.runtimeType, e.runtimeType);
      expect(back.toJson(), e.toJson());
    }
  });

  test('JSON shape', () {
    expect(events[1].toJson(), {
      'type': 'revised',
      'id': 'b',
      'date': '2026-12-19',
      'createdAt': '2026-12-19T08:30:00.000Z',
      'start': 6222,
      'end': 6225,
      'ruleId': 'r1',
    });
    expect(events[6].toJson()['track'], 'new');
    expect(events[4].toJson()['strength'], 'weak');
    expect(events[3].toJson()['source'], 'map');
  });

  test('revisions without a source (older exports) come from a task', () {
    final old = {
      'type': 'revised',
      'id': 'x',
      'date': '2026-12-01',
      'createdAt': '2026-12-01T08:30:00.000Z',
      'start': 6222,
      'end': 6225,
      'ruleId': null,
    };
    final e = Event.fromJson(old) as Revised;
    expect(e.source, RevisionSource.task);
    expect(e.toJson(), old);
    expect(
      () => Event.fromJson({...old, 'source': 'quiz'}),
      throwsFormatException,
    );
  });

  test('rejects invalid events', () {
    final good = events.first.toJson();
    expect(
      () => Event.fromJson({...good, 'type': 'quizzed'}),
      throwsFormatException,
    );
    expect(() => Event.fromJson({...good, 'end': 7000}), throwsFormatException);
    expect(() => Event.fromJson({...good, 'start': 0}), throwsFormatException);
    expect(
      () => Event.fromJson({...good, 'date': '19/12/2026'}),
      throwsFormatException,
    );
    expect(
      () => Event.fromJson({...events[6].toJson(), 'track': 'old'}),
      throwsFormatException,
    );
  });

  test('orders by date then creation time', () {
    final early = Memorized(
      id: 'x',
      date: d('2026-12-18'),
      createdAt: DateTime.utc(2026, 12, 25),
      range: surah(1),
    );
    final late = Memorized(
      id: 'y',
      date: d('2026-12-19'),
      createdAt: DateTime.utc(2026, 12, 19),
      range: surah(1),
    );
    final later = Memorized(
      id: 'z',
      date: d('2026-12-19'),
      createdAt: DateTime.utc(2026, 12, 20),
      range: surah(1),
    );
    expect(Event.compare(early, late), lessThan(0));
    expect(Event.compare(later, late), greaterThan(0));
  });
}
