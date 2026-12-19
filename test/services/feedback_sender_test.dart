import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rasikh/services/diagnostics/error_log.dart';
import 'package:rasikh/services/diagnostics/text_store.dart';
import 'package:rasikh/services/feedback/feedback_report.dart';
import 'package:rasikh/services/feedback/feedback_sender.dart';

import '../helpers/memory_log.dart';

FeedbackReport report(String id) => FeedbackReport(
  id: id,
  kind: FeedbackKind.suggestion,
  message: 'message $id',
  createdAt: DateTime.utc(2026, 12, 19),
  appVersion: '0.1.0',
  locale: 'en',
  os: 'Android',
);

/// A fake server answering with [statuses] in turn (the last one repeats);
/// a status of 0 means the network is down.
class FakeServer {
  FakeServer(this.statuses);

  List<int> statuses;
  final requests = <http.Request>[];

  late final client = MockClient((request) async {
    requests.add(request);
    final status = statuses.length > 1 ? statuses.removeAt(0) : statuses.first;
    if (status == 0) throw http.ClientException('offline');
    return http.Response('{}', status);
  });

  List<String> get sentIds => [
    for (final r in requests)
      RegExp(r'"event_id":"(\w+)"').firstMatch(r.body)!.group(1)!,
  ];
}

void main() {
  var clock = DateTime.utc(2026, 12, 19, 10);
  late MemoryTextStore store;

  FeedbackSender sender(FakeServer server) =>
      FeedbackSender(store: store, client: server.client, now: () => clock);

  setUp(() {
    clock = DateTime.utc(2026, 12, 19, 10);
    store = MemoryTextStore();
  });

  test('a report is posted to the envelope endpoint', () async {
    final server = FakeServer([200]);
    expect(await sender(server).send(report('a')), SendOutcome.sent);
    final request = server.requests.single;
    expect(request.method, 'POST');
    expect(
      request.url.toString(),
      'https://app.glitchtip.com/api/30806/envelope/',
    );
    expect(request.headers['X-Sentry-Auth'], contains('sentry_key='));
    expect(request.body, feedbackEnvelope(report('a')));
    expect(await sender(server).pendingCount(), 0);
  });

  test('offline reports are queued and sent with the next report', () async {
    final server = FakeServer([0]);
    expect(await sender(server).send(report('a')), SendOutcome.queued);
    expect(await sender(server).pendingCount(), 1);

    server.statuses = [200];
    expect(await sender(server).send(report('b')), SendOutcome.sent);
    expect(server.sentIds, ['a', 'a', 'b']);
    expect(await sender(server).pendingCount(), 0);
  });

  test('queued reports are retried by flush (app start)', () async {
    final server = FakeServer([503]);
    await sender(server).send(report('a'));
    expect(await sender(server).flush(), 1);
    server.statuses = [202];
    expect(await sender(server).flush(), 0);
    expect(server.sentIds, ['a', 'a', 'a']);
  });

  test('flush with nothing queued makes no request', () async {
    final server = FakeServer([200]);
    expect(await sender(server).flush(), 0);
    expect(server.requests, isEmpty);
  });

  test('a rejected report is retried a few times, then dropped', () async {
    final server = FakeServer([400]);
    final s = sender(server);
    expect(await s.send(report('a')), SendOutcome.queued);
    expect(await s.flush(), 1);
    expect(await s.flush(), 0);
    expect(server.requests, hasLength(3));
  });

  test('a rejected report does not block the others', () async {
    final server = FakeServer([0]);
    final s = sender(server);
    await s.send(report('a'));
    await s.send(report('b'));
    server.statuses = [400, 200];
    expect(await s.flush(), 1);
    expect(server.sentIds.skip(2), ['a', 'b']);
  });

  test('at most five reports an hour', () async {
    final server = FakeServer([200]);
    final s = sender(server);
    for (var i = 0; i < 5; i++) {
      expect(await s.send(report('r$i')), SendOutcome.sent);
    }
    expect(await s.canSend(), isFalse);
    expect(await s.send(report('r5')), SendOutcome.rateLimited);
    expect(server.requests, hasLength(5));

    clock = clock.add(const Duration(minutes: 61));
    expect(await s.canSend(), isTrue);
    expect(await s.send(report('r6')), SendOutcome.sent);
  });

  test('the queue keeps only the newest reports', () async {
    final server = FakeServer([0]);
    final s = FeedbackSender(
      store: store,
      client: server.client,
      now: () => clock,
      maxPerHour: 100,
      maxQueued: 2,
    );
    for (final id in ['a', 'b', 'c']) {
      await s.send(report(id));
    }
    server.statuses = [200];
    await s.flush();
    expect(server.sentIds.skip(3), ['b', 'c']);
  });

  test('an unreadable queue file starts empty', () async {
    store.text = 'garbage';
    final server = FakeServer([200]);
    expect(await sender(server).flush(), 0);
    expect(await sender(server).send(report('a')), SendOutcome.sent);
  });

  test('sending failures are written to the error log', () async {
    final log = attachMemoryLog();
    await sender(FakeServer([0])).send(report('a'));
    await sender(FakeServer([400])).send(report('b'));
    final entries = await log.entries();
    expect(entries.map((e) => e.source), everyElement('feedback.send'));
    expect(entries.first.error, contains('offline'));
    expect(entries.last.error, contains('HTTP 400'));
    // Only technical details: never the message itself.
    expect(entries.map((e) => e.error).join(), isNot(contains('message')));
  });

  group('sent log entries are removed once delivered', () {
    var logClock = DateTime.utc(2026, 12, 19, 9);
    late ErrorLog log;

    Future<void> record(String error) {
      logClock = logClock.add(const Duration(minutes: 1));
      return log.record(error, null, source: 'test');
    }

    Future<FeedbackReport> withLog(String id) async => FeedbackReport(
      id: id,
      kind: FeedbackKind.bug,
      message: 'message $id',
      createdAt: DateTime.utc(2026, 12, 19),
      appVersion: '0.1.0',
      locale: 'en',
      os: 'Android',
      log: await log.entries(),
    );

    FeedbackSender logSender(FakeServer server) => FeedbackSender(
      store: store,
      client: server.client,
      errorLog: log,
      now: () => clock,
    );

    Future<List<String>> errors() async => [
      for (final e in await log.entries()) e.error,
    ];

    setUp(() {
      logClock = DateTime.utc(2026, 12, 19, 9);
      log = ErrorLog(MemoryTextStore(), now: () => logClock);
    });

    test('right away', () async {
      await record('one');
      await record('two');
      final r = await withLog('a');
      expect(await logSender(FakeServer([200])).send(r), SendOutcome.sent);
      expect(await errors(), isEmpty);
    });

    test('only after a queued report is sent; newer entries stay', () async {
      await record('one');
      final r = await withLog('a');
      final server = FakeServer([0]);
      expect(await logSender(server).send(r), SendOutcome.queued);
      expect(await errors(), ['one']);

      await record('two');
      server.statuses = [200];
      expect(await logSender(server).flush(), 0);
      expect(await errors(), ['two']);
    });

    test('a rejected report removes nothing', () async {
      await record('one');
      await logSender(FakeServer([400])).send(await withLog('a'));
      expect(await errors(), ['one']);
    });

    test('reports without the log leave it as is', () async {
      await record('one');
      await logSender(FakeServer([200])).send(report('a'));
      expect(await errors(), ['one']);
    });
  });
}
