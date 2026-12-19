import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/services/diagnostics/error_log.dart';
import 'package:rasikh/services/diagnostics/text_store.dart';
import 'package:rasikh/services/feedback/feedback_report.dart';

void main() {
  var clock = DateTime.utc(2026, 12, 19, 10);
  ErrorLog log(
    MemoryTextStore store, {
    int maxEntries = 50,
    int maxBytes = 1 << 20,
  }) => ErrorLog(
    store,
    os: 'Android 14 (API 34)',
    appVersion: '0.1.0',
    maxEntries: maxEntries,
    maxBytes: maxBytes,
    now: () => clock,
  );

  setUp(() => clock = DateTime.utc(2026, 12, 19, 10));

  test('records errors with stack, version and system, oldest first', () async {
    final store = MemoryTextStore();
    final l = log(store);
    await l.record(StateError('first'), StackTrace.fromString('#0 a'));
    clock = clock.add(const Duration(minutes: 1));
    await l.record(ArgumentError('second'), null, source: 'platform');
    final entries = await l.entries();
    expect(entries.map((e) => e.error), [
      'Bad state: first',
      'Invalid argument(s): second',
    ]);
    expect(entries.first.stack, '#0 a');
    expect(entries.first.appVersion, '0.1.0');
    expect(entries.first.os, 'Android 14 (API 34)');
    expect(entries.last.source, 'platform');
    expect(entries.last.stack, isNull);
  });

  test('keeps only the newest entries', () async {
    final l = log(MemoryTextStore(), maxEntries: 3);
    for (var i = 0; i < 5; i++) {
      clock = clock.add(const Duration(minutes: 1));
      await l.record('error $i', null);
    }
    expect((await l.entries()).map((e) => e.error), [
      'error 2',
      'error 3',
      'error 4',
    ]);
  });

  test('keeps the stored log under the size cap', () async {
    final store = MemoryTextStore();
    final l = log(store, maxBytes: 1000);
    for (var i = 0; i < 20; i++) {
      clock = clock.add(const Duration(minutes: 1));
      await l.record('error $i ${'x' * 100}', null);
    }
    expect(store.text!.length, lessThanOrEqualTo(1000));
    final entries = await l.entries();
    expect(entries, isNotEmpty);
    expect(entries.last.error, startsWith('error 19 '));
  });

  test('cuts long errors and stacks', () async {
    final l = log(MemoryTextStore());
    await l.record('e' * 5000, StackTrace.fromString('s' * 10000));
    final entry = (await l.entries()).single;
    expect(entry.error.length, ErrorLogEntry.maxErrorLength + 1);
    expect(entry.stack!.length, ErrorLogEntry.maxStackLength + 1);
  });

  test('records a quickly repeated error once', () async {
    final l = log(MemoryTextStore());
    await l.record('same', null);
    clock = clock.add(const Duration(seconds: 1));
    await l.record('same', null);
    clock = clock.add(const Duration(minutes: 1));
    await l.record('same', null);
    expect(await l.entries(), hasLength(2));
  });

  test('skips unreadable lines and clears', () async {
    final store = MemoryTextStore('not json\n');
    final l = log(store);
    await l.record('ok', null);
    expect((await l.entries()).single.error, 'ok');
    await l.clear();
    expect(await l.entries(), isEmpty);
  });

  test('concurrent records are all kept', () async {
    final l = log(MemoryTextStore());
    await Future.wait([
      for (var i = 0; i < 10; i++) l.record('error $i', null),
    ]);
    expect(await l.entries(), hasLength(10));
  });

  test('native crash lines are read, kept and included in a report', () async {
    // As written by CrashLog.kt.
    const native =
        '{"time":"2026-12-19T09:30:00.000Z",'
        '"error":"java.lang.IllegalStateException: You need to use a '
        'Theme.AppCompat theme (or descendant) with this activity.",'
        '"stack":"java.lang.IllegalStateException: ...\\n\\tat '
        'androidx.appcompat.app.AppCompatDelegateImpl.onPostCreate",'
        '"source":"android","appVersion":"0.1.0+4",'
        '"os":"Android 17 (API 37)"}\n';
    final store = MemoryTextStore(native);
    final l = log(store);

    var entries = await l.entries();
    expect(entries, hasLength(1));
    final crash = entries.single;
    expect(crash.source, 'android');
    expect(crash.time, DateTime.utc(2026, 12, 19, 9, 30));
    expect(crash.error, startsWith('java.lang.IllegalStateException'));
    expect(crash.stack, contains('\tat androidx.appcompat'));
    expect(crash.appVersion, '0.1.0+4');
    expect(crash.os, 'Android 17 (API 37)');

    // A later Dart entry keeps the native one.
    await l.record(StateError('later'), null);
    entries = await l.entries();
    expect(entries.map((e) => e.source), ['android', null]);

    final event = feedbackEvent(
      FeedbackReport(
        id: '0123456789abcdef0123456789abcdef',
        kind: FeedbackKind.bug,
        message: 'Update crashed',
        createdAt: DateTime.utc(2026, 12, 19, 10),
        appVersion: '0.1.0+4',
        locale: 'en',
        os: 'Android 17 (API 37)',
        log: entries,
      ),
    );
    final extra = event['extra']! as Map<String, Object?>;
    final logged = extra['error_log']! as List<Object?>;
    expect((logged.first! as Map<String, Object?>)['source'], 'android');
  });

  test('entries without version or system are still read', () async {
    final store = MemoryTextStore(
      '{"time":"2026-12-19T09:30:00Z","error":"boom","source":"android"}\n'
      'not json\n',
    );
    final entries = await log(store).entries();
    expect(entries.single.error, 'boom');
    expect(entries.single.appVersion, 'unknown');
    expect(entries.single.os, 'unknown');
  });
}
