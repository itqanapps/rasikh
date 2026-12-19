import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/export_import.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'fixtures.dart';
import 'test_db.dart';

final _now = DateTime.utc(2026, 12, 19, 9, 15);

Future<AppDatabase> _populated() async {
  final db = memoryDatabase();
  await EventsRepository(db).addAll(sampleEvents());
  final plans = PlanRepository(db, clock: () => _now);
  await plans.save(samplePlan());
  await plans.save(
    PlanPreset.monthlyKhatm.build(
      id: 'p2',
      name: 'شهرية',
      createdAt: LocalDate(2026, 12, 10),
    ),
  );
  final settings = SettingsRepository(db);
  await settings.set(SettingKeys.language, AppLanguage.en);
  await settings.set(SettingKeys.themeMode, ThemeMode.dark);
  await settings.set(SettingKeys.hijriOffset, -1);
  return db;
}

Future<String> _export(AppDatabase db) async =>
    encodeBackup(await exportBackup(db, appVersion: '0.1.0', now: _now));

Map<String, Object?> _validDoc() => {
  'format': 'rasikh',
  'version': 1,
  'exportedAt': '2026-12-19T09:15:00.000Z',
  'appVersion': '0.1.0',
  'settings': {'language': 'en'},
  'plans': [
    {
      'isActive': true,
      'createdAt': '2026-12-01T08:00:00.000Z',
      'updatedAt': '2026-12-01T08:00:00.000Z',
      'plan': samplePlan().toJson(),
    },
  ],
  'events': eventsJson(sampleEvents()),
};

void main() {
  group('export', () {
    test('writes the documented structure', () async {
      final doc =
          jsonDecode(await _export(await _populated())) as Map<String, Object?>;
      expect(doc['format'], 'rasikh');
      expect(doc['version'], 1);
      expect(doc['exportedAt'], '2026-12-19T09:15:00.000Z');
      expect(doc['appVersion'], '0.1.0');
      expect(doc['settings'], {
        'language': 'en',
        'themeMode': 'dark',
        'hijriOffset': '-1',
      });
      final plans = doc['plans'] as List;
      expect(plans, hasLength(2));
      expect((plans.first as Map)['isActive'], isTrue);
      expect((plans.last as Map)['isActive'], isFalse);
      expect(((plans.first as Map)['plan'] as Map)['id'], 'p1');
      expect(doc['events'], sortedJson(sampleEvents()));
    });

    test('of an empty database', () async {
      final backup = await exportBackup(
        memoryDatabase(),
        appVersion: '0.1.0',
        now: _now,
      );
      expect(backup.settings, isEmpty);
      expect(backup.plans, isEmpty);
      expect(backup.events, isEmpty);
    });
  });

  group('round trip', () {
    test('export then import reproduces all data', () async {
      final text = await _export(await _populated());

      final target = memoryDatabase();
      await importBackup(target, decodeBackup(text));

      expect(await _export(target), text);
      expect((await PlanRepository(target).active())!.id, 'p1');
      final settings = await SettingsRepository(target).load();
      expect(settings.language, AppLanguage.en);
      expect(settings.hijriOffset, -1);
      expect(
        eventsJson(await EventsRepository(target).all()),
        sortedJson(sampleEvents()),
      );
    });

    test('revisions keep their source; older exports have none', () async {
      final at = DateTime.utc(2026, 12, 18, 7);
      final range = Quran.surah(114).range;
      final old = {
        'type': 'revised',
        'id': 'old',
        'date': '2026-12-18',
        'createdAt': '2026-12-18T07:00:00.000Z',
        'start': range.start,
        'end': range.end,
        'ruleId': null,
      };
      final fromMap = Revised(
        id: 'map',
        date: LocalDate(2026, 12, 18),
        createdAt: at.add(const Duration(seconds: 1)),
        range: range,
        source: RevisionSource.map,
      );
      final doc = _validDoc()..['events'] = [old, fromMap.toJson()];

      final target = memoryDatabase();
      await importBackup(target, decodeBackup(jsonEncode(doc)));
      final events = (await EventsRepository(target).all()).cast<Revised>();
      expect(
        [for (final e in events) e.source],
        [RevisionSource.task, RevisionSource.map],
      );

      final again = memoryDatabase();
      await importBackup(again, decodeBackup(await _export(target)));
      expect(eventsJson(await EventsRepository(again).all()), [
        old,
        fromMap.toJson(),
      ]);
    });

    test('import replaces existing data', () async {
      final target = await _populated();
      final doc = _validDoc()
        ..['settings'] = <String, String>{}
        ..['events'] = eventsJson(sampleEvents().take(1));
      await importBackup(target, Backup.fromJson(doc));

      final events = await EventsRepository(target).all();
      expect(events.single.id, 'r1');
      expect(
        [for (final p in await PlanRepository(target).all()) p.plan.id],
        ['p1'],
      );
      expect((await SettingsRepository(target).load()).values, isEmpty);
    });

    test('update state stays with the installation', () async {
      final source = await _populated();
      await SettingsRepository(source)
          .set(SettingKeys.updateSkipped, '0.2.0+3');
      final text = await _export(source);
      expect(text, isNot(contains('updateSkipped')));

      final target = memoryDatabase();
      final settings = SettingsRepository(target);
      await settings.set(SettingKeys.updatePrompts, false);
      final doc = jsonDecode(text) as Map<String, Object?>;
      (doc['settings']! as Map)['updateSkipped'] = '9.9.9';
      await importBackup(target, Backup.fromJson(doc));

      final imported = await settings.load();
      expect(imported.language, AppLanguage.en);
      expect(imported.updatePrompts, isFalse);
      expect(imported.updateSkipped, isNull);
    });

    test('a failing import changes nothing', () async {
      final target = await _populated();
      final before = await _export(target);
      final event = sampleEvents().first;
      final bad = Backup(
        exportedAt: _now,
        appVersion: '0.1.0',
        settings: const {},
        plans: const [],
        events: [event, event],
      );
      await expectLater(importBackup(target, bad), throwsA(anything));
      expect(await _export(target), before);
    });
  });

  group('rejects invalid files', () {
    void expectRejected(Object? doc, ImportErrorKind kind) {
      final text = doc is String ? doc : jsonEncode(doc);
      expect(
        () => decodeBackup(text),
        throwsA(isA<ImportException>().having((e) => e.kind, 'kind', kind)),
      );
    }

    Map<String, Object?> withField(String key, Object? value) =>
        _validDoc()..[key] = value;

    test('the valid sample is accepted', () {
      final backup = decodeBackup(jsonEncode(_validDoc()));
      expect(backup.events, hasLength(6));
      expect(backup.plans.single.plan, samplePlan());
    });

    test('not JSON', () {
      expectRejected('', ImportErrorKind.notJson);
      expectRejected('{"format": "rasikh"', ImportErrorKind.notJson);
    });

    test('not a Rasikh export', () {
      expectRejected([1, 2], ImportErrorKind.notRasikh);
      expectRejected('"rasikh"', ImportErrorKind.notRasikh);
      expectRejected(_validDoc()..remove('format'), ImportErrorKind.notRasikh);
      expectRejected(withField('format', 'other'), ImportErrorKind.notRasikh);
    });

    test('unsupported version', () {
      expectRejected(
        withField('version', 2),
        ImportErrorKind.unsupportedVersion,
      );
      expectRejected(
        withField('version', 0),
        ImportErrorKind.unsupportedVersion,
      );
    });

    test('invalid metadata', () {
      expectRejected(withField('version', '1'), ImportErrorKind.invalidData);
      expectRejected(
        withField('exportedAt', 'yesterday'),
        ImportErrorKind.invalidData,
      );
      expectRejected(withField('appVersion', 1), ImportErrorKind.invalidData);
    });

    test('missing or mistyped sections', () {
      for (final key in ['settings', 'plans', 'events']) {
        expectRejected(_validDoc()..remove(key), ImportErrorKind.invalidData);
        expectRejected(withField(key, 'x'), ImportErrorKind.invalidData);
      }
      expectRejected(
        withField('settings', {'language': 1}),
        ImportErrorKind.invalidData,
      );
    });

    test('invalid events', () {
      final events = eventsJson(sampleEvents());
      expectRejected(
        withField('events', [
          ...events,
          {...events.first, 'id': 'x', 'type': 'listened'},
        ]),
        ImportErrorKind.invalidData,
      );
      expectRejected(
        withField('events', [
          {...events.first, 'start': 0},
        ]),
        ImportErrorKind.invalidData,
      );
      expectRejected(
        withField('events', [
          {...events.first, 'end': 6237},
        ]),
        ImportErrorKind.invalidData,
      );
      expectRejected(withField('events', [1]), ImportErrorKind.invalidData);
      expectRejected(
        withField('events', [events.first, events.first]),
        ImportErrorKind.invalidData,
      );
    });

    test('invalid plans', () {
      final entry = (_validDoc()['plans'] as List).single as Map;
      final planJson = samplePlan().toJson();
      expectRejected(
        withField('plans', [
          {
            ...entry,
            'plan': {...planJson, 'version': 99},
          },
        ]),
        ImportErrorKind.invalidData,
      );
      expectRejected(
        withField('plans', [
          {...entry, 'isActive': 'yes'},
        ]),
        ImportErrorKind.invalidData,
      );
      expectRejected(
        withField('plans', [entry, entry]),
        ImportErrorKind.invalidData,
      );
      expectRejected(
        withField('plans', [
          entry,
          {...entry, 'plan': samplePlan(id: 'p2').toJson()},
        ]),
        ImportErrorKind.invalidData,
      );
    });

    test('errors name the problem', () {
      final events = eventsJson(sampleEvents());
      expect(
        () => decodeBackup(
          jsonEncode(
            withField('events', [
              events.first,
              {...events.last, 'start': -3},
            ]),
          ),
        ),
        throwsA(
          isA<ImportException>().having(
            (e) => e.detail,
            'detail',
            startsWith('events[1]'),
          ),
        ),
      );
    });
  });
}
