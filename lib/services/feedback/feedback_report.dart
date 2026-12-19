import 'dart:convert';

import '../diagnostics/error_log.dart';

/// What a problem report is about.
enum FeedbackKind { bug, suggestion, other }

/// A problem report or suggestion written by the user. Everything in it is
/// shown to the user before sending.
class FeedbackReport {
  const FeedbackReport({
    required this.id,
    required this.kind,
    required this.message,
    this.email,
    required this.createdAt,
    required this.appVersion,
    required this.locale,
    required this.os,
    this.model,
    this.log,
  });

  /// 32 hex digits; also the GlitchTip event id.
  final String id;
  final FeedbackKind kind;
  final String message;

  /// Optional address for a reply.
  final String? email;
  final DateTime createdAt;
  final String appVersion;

  /// UI language code, e.g. «ar».
  final String locale;
  final String os;
  final String? model;

  /// Error log entries, only when the user chose to include them.
  final List<ErrorLogEntry>? log;
}

/// Where and how reports are delivered: a Sentry-style DSN
/// (`https://<key>@<host>/<project id>`).
class FeedbackEndpoint {
  FeedbackEndpoint.fromDsn(this.dsn) {
    final uri = Uri.parse(dsn);
    key = uri.userInfo;
    final project = uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    envelopeUrl = uri.replace(userInfo: '', path: '/api/$project/envelope/');
  }

  final String dsn;
  late final String key;

  /// The envelope ingestion URL, e.g.
  /// `https://app.glitchtip.com/api/30806/envelope/`.
  late final Uri envelopeUrl;

  /// Request headers for a client called `rasikh/<appVersion>`.
  Map<String, String> headers(String appVersion) => {
    'Content-Type': 'application/x-sentry-envelope',
    'X-Sentry-Auth':
        'Sentry sentry_version=7, sentry_client=rasikh/$appVersion, '
        'sentry_key=$key',
  };
}

const _kindTitles = {
  FeedbackKind.bug: 'Bug',
  FeedbackKind.suggestion: 'Suggestion',
  FeedbackKind.other: 'Feedback',
};

/// The report as a message-level event: it shows up in the issue list
/// titled «Bug: …» followed by the message, with kind, version, language and system as tags
/// and the error log (if included) as extra data. Each report is its own
/// issue.
Map<String, Object?> feedbackEvent(FeedbackReport r) => {
  'event_id': r.id,
  'timestamp': r.createdAt.toUtc().toIso8601String(),
  'platform': 'other',
  'level': r.kind == FeedbackKind.bug ? 'error' : 'info',
  'logger': 'feedback',
  'message': {'formatted': '${_kindTitles[r.kind]}: ${r.message}'},
  'release': 'rasikh@${r.appVersion}',
  'fingerprint': ['feedback', r.id],
  'tags': {
    'kind': r.kind.name,
    'app_version': r.appVersion,
    'locale': r.locale,
    'os': r.os,
    if (r.model != null) 'device': r.model,
    'error_log': r.log == null ? 'no' : 'yes',
  },
  if (r.email != null) 'user': {'email': r.email},
  if (r.log != null)
    'extra': {
      'error_log': [for (final e in r.log!) e.toJson()],
    },
};

/// The report as a user feedback item linked to [feedbackEvent], so it is
/// also listed with the project's user reports.
Map<String, Object?> feedbackUserReport(FeedbackReport r) => {
  'event_id': r.id,
  'name': '',
  'email': r.email ?? '',
  'comments': r.message,
};

/// The request body: an envelope with the event and the user report.
String feedbackEnvelope(FeedbackReport r) {
  final event = jsonEncode(feedbackEvent(r));
  final userReport = jsonEncode(feedbackUserReport(r));
  String item(String type, String payload) =>
      '${jsonEncode({'type': type, 'length': utf8.encode(payload).length})}\n'
      '$payload\n';
  return '${jsonEncode({'event_id': r.id})}\n'
      '${item('event', event)}'
      '${item('user_report', userReport)}';
}

/// The same content as [feedbackEnvelope], formatted for reading.
String feedbackPreview(FeedbackReport r) {
  const json = JsonEncoder.withIndent('  ');
  return '${json.convert(feedbackEvent(r))}\n\n'
      '${json.convert(feedbackUserReport(r))}';
}
