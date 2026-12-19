import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/services/diagnostics/error_log.dart';
import 'package:rasikh/services/feedback/feedback_report.dart';
import 'package:rasikh/services/feedback/feedback_sender.dart';

const id = '0123456789abcdef0123456789abcdef';

FeedbackReport report({String? email, List<ErrorLogEntry>? log}) =>
    FeedbackReport(
      id: id,
      kind: FeedbackKind.bug,
      message: 'تعطل التطبيق',
      email: email,
      createdAt: DateTime.utc(2026, 12, 19, 10),
      appVersion: '0.1.0',
      locale: 'ar',
      os: 'Android 14 (API 34)',
      model: 'Google Pixel 7',
      log: log,
    );

void main() {
  test('the DSN gives the envelope URL and auth header', () {
    final endpoint = FeedbackEndpoint.fromDsn(feedbackDsn);
    expect(
      endpoint.envelopeUrl.toString(),
      'https://app.glitchtip.com/api/30806/envelope/',
    );
    final headers = endpoint.headers('0.1.0');
    expect(headers['Content-Type'], 'application/x-sentry-envelope');
    expect(
      headers['X-Sentry-Auth'],
      'Sentry sentry_version=7, sentry_client=rasikh/0.1.0, '
      'sentry_key=837deda6de2f4e44bb37762b50ccf561',
    );
  });

  test('the event carries the message, tags and no log by default', () {
    final event = feedbackEvent(report());
    expect(event['event_id'], id);
    expect(event['timestamp'], '2026-12-19T10:00:00.000Z');
    expect(event['level'], 'error');
    expect(event['message'], {'formatted': 'Bug: تعطل التطبيق'});
    expect(event['release'], 'rasikh@0.1.0');
    expect(event['fingerprint'], ['feedback', id]);
    expect(event['tags'], {
      'kind': 'bug',
      'app_version': '0.1.0',
      'locale': 'ar',
      'os': 'Android 14 (API 34)',
      'device': 'Google Pixel 7',
      'error_log': 'no',
    });
    expect(event.containsKey('user'), isFalse);
    expect(event.containsKey('extra'), isFalse);
  });

  test('email and the error log are included only when given', () {
    final entry = ErrorLogEntry(
      time: DateTime.utc(2026, 12, 18),
      error: 'Bad state: x',
      stack: '#0 main',
      appVersion: '0.1.0',
      os: 'Android 14 (API 34)',
    );
    final event = feedbackEvent(report(email: 'a@b.co', log: [entry]));
    expect(event['user'], {'email': 'a@b.co'});
    expect((event['tags']! as Map)['error_log'], 'yes');
    expect(event['extra'], {
      'error_log': [entry.toJson()],
    });
    expect(feedbackUserReport(report(email: 'a@b.co')), {
      'event_id': id,
      'name': '',
      'email': 'a@b.co',
      'comments': 'تعطل التطبيق',
    });
  });

  test(
    'the envelope holds the event and the user report with byte lengths',
    () {
      final r = report();
      final lines = feedbackEnvelope(r).split('\n');
      expect(lines, hasLength(6));
      expect(lines.last, isEmpty);
      expect(jsonDecode(lines[0]), {'event_id': id});
      final eventHeader = jsonDecode(lines[1]) as Map;
      expect(eventHeader['type'], 'event');
      expect(eventHeader['length'], utf8.encode(lines[2]).length);
      expect(jsonDecode(lines[2]), feedbackEvent(r));
      final reportHeader = jsonDecode(lines[3]) as Map;
      expect(reportHeader['type'], 'user_report');
      expect(reportHeader['length'], utf8.encode(lines[4]).length);
      expect(jsonDecode(lines[4]), feedbackUserReport(r));
    },
  );

  test('the preview shows the same content', () {
    final preview = feedbackPreview(report(email: 'a@b.co'));
    expect(preview, contains('"formatted": "Bug: تعطل التطبيق"'));
    expect(preview, contains('"email": "a@b.co"'));
  });
}
