import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../app/app_info.dart';
import '../diagnostics/error_log.dart';
import '../diagnostics/log_error.dart';
import '../diagnostics/text_store.dart';
import 'feedback_report.dart';

/// The project problem reports go to. Public by design: it only allows
/// sending reports.
const feedbackDsn =
    'https://837deda6de2f4e44bb37762b50ccf561@app.glitchtip.com/30806';

/// What happened to a report the user sent.
enum SendOutcome {
  /// Delivered.
  sent,

  /// Saved on the device; it is sent later (next app start or next report).
  queued,

  /// Too many reports in a short time; nothing was saved.
  rateLimited,
}

/// Sends problem reports, keeping them in a local queue until they are
/// delivered. Nothing is sent unless the user sends a report; queued ones
/// are retried on app start and with the next report.
class FeedbackSender {
  FeedbackSender({
    required this.store,
    required this.client,
    this.errorLog,
    FeedbackEndpoint? endpoint,
    DateTime Function()? now,
    this.maxPerHour = 5,
    this.maxQueued = 20,
    this.maxAttempts = 3,
    this.timeout = const Duration(seconds: 20),
  }) : _endpoint = endpoint ?? FeedbackEndpoint.fromDsn(feedbackDsn),
       _now = now ?? DateTime.now;

  /// Where the queue is kept.
  final TextStore store;
  final http.Client client;

  /// The log whose entries are removed once a report that included them is
  /// delivered.
  final ErrorLog? errorLog;
  final FeedbackEndpoint _endpoint;
  final DateTime Function() _now;

  /// Most reports accepted in any hour.
  final int maxPerHour;

  /// Most reports kept waiting; the oldest is dropped beyond this.
  final int maxQueued;

  /// Times a report the server rejects is retried before it is dropped.
  final int maxAttempts;

  /// Longest wait for one request.
  final Duration timeout;

  Future<void> _queue = Future.value();

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Whether another report may be sent now (the hourly limit).
  Future<bool> canSend() => _locked(() async => _allowed(await _load()));

  bool _allowed(_QueueState state) {
    final hourAgo = _now().subtract(const Duration(hours: 1));
    return state.submitted.where((t) => t.isAfter(hourAgo)).length < maxPerHour;
  }

  /// Queues [report] and tries to send it with any earlier ones.
  Future<SendOutcome> send(FeedbackReport report) => _locked(() async {
    final state = await _load();
    if (!_allowed(state)) return SendOutcome.rateLimited;
    final hourAgo = _now().subtract(const Duration(hours: 1));
    state.submitted
      ..removeWhere((t) => !t.isAfter(hourAgo))
      ..add(_now());
    state.pending.add(
      _Pending(report.id, feedbackEnvelope(report), 0, [
        for (final e in report.log ?? const <ErrorLogEntry>[]) e.key,
      ]),
    );
    while (state.pending.length > maxQueued) {
      state.pending.removeAt(0);
    }
    await _save(state);
    await _flush(state);
    return state.pending.any((p) => p.id == report.id)
        ? SendOutcome.queued
        : SendOutcome.sent;
  });

  /// Tries to send queued reports. Returns how many are still waiting.
  Future<int> flush() => _locked(() async {
    final state = await _load();
    if (state.pending.isNotEmpty) await _flush(state);
    return state.pending.length;
  });

  /// How many reports are waiting to be sent.
  Future<int> pendingCount() =>
      _locked(() async => (await _load()).pending.length);

  /// Tries each queued report once, oldest first.
  Future<void> _flush(_QueueState state) async {
    for (final item in [...state.pending]) {
      final int status;
      try {
        final response = await client
            .post(
              _endpoint.envelopeUrl,
              headers: _endpoint.headers(appVersion),
              body: item.body,
            )
            .timeout(timeout);
        status = response.statusCode;
      } on Object catch (e, s) {
        // Offline or unreachable: keep everything for later.
        logError('feedback.send', e, s);
        return;
      }
      if (status < 200 || status >= 300) {
        logError('feedback.send', FeedbackRejected(status));
      }
      if (status == 429 || status >= 500) {
        // The server is busy or down: try again later.
        return;
      }
      state.pending.remove(item);
      if (status < 200 || status >= 300) {
        // Rejected: retry a few times (e.g. a temporary configuration
        // problem), then drop it so it cannot block the queue.
        if (item.attempts + 1 < maxAttempts) {
          state.pending.add(
            _Pending(item.id, item.body, item.attempts + 1, item.logKeys),
          );
        }
      }
      await _save(state);
      if (status >= 200 && status < 300) {
        // Delivered: the log entries it carried are no longer needed here.
        await errorLog?.remove(item.logKeys);
      }
    }
  }

  Future<_QueueState> _load() async {
    final text = await store.read();
    if (text == null || text.isEmpty) return _QueueState([], []);
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return _QueueState(
        [
          for (final p in json['pending']! as List)
            _Pending.fromJson(p as Map<String, Object?>),
        ],
        [
          for (final t in json['submitted']! as List)
            DateTime.parse(t as String),
        ],
      );
    } on Object {
      return _QueueState([], []);
    }
  }

  Future<void> _save(_QueueState state) => store.write(
    jsonEncode({
      'pending': [for (final p in state.pending) p.toJson()],
      'submitted': [
        for (final t in state.submitted) t.toUtc().toIso8601String(),
      ],
    }),
  );
}

class _QueueState {
  _QueueState(this.pending, this.submitted);

  final List<_Pending> pending;
  final List<DateTime> submitted;
}

class _Pending {
  _Pending(this.id, this.body, this.attempts, this.logKeys);

  factory _Pending.fromJson(Map<String, Object?> json) => _Pending(
    json['id']! as String,
    json['body']! as String,
    json['attempts']! as int,
    [for (final k in json['logKeys'] as List? ?? const []) k as String],
  );

  final String id;

  /// The request body, built when the user sent it, so what is delivered
  /// is exactly what they saw.
  final String body;
  final int attempts;

  /// Keys of the error log entries included in the report.
  final List<String> logKeys;

  Map<String, Object?> toJson() => {
    'id': id,
    'body': body,
    'attempts': attempts,
    if (logKeys.isNotEmpty) 'logKeys': logKeys,
  };
}

/// A client that is always offline, the default outside the app (tests).
class _OfflineClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Future.error(http.ClientException('offline', request.url));
}

/// The report sender. Overridden in `main` with a real HTTP client and a
/// queue stored in a file.
final feedbackSenderProvider = Provider<FeedbackSender>(
  (ref) => FeedbackSender(store: MemoryTextStore(), client: _OfflineClient()),
);

/// A report the server did not accept, as recorded in the error log.
class FeedbackRejected implements Exception {
  const FeedbackRejected(this.status);

  final int status;

  @override
  String toString() => 'FeedbackRejected: HTTP $status';
}
