import 'dart:async';

import 'package:flutter/foundation.dart';

import 'error_log.dart';

ErrorLog? _log;

/// Makes [logError] write to [log]. Called once in `main` (and in tests).
void attachErrorLog(ErrorLog? log) => _log = log;

/// Records a failure that the app handled (so it is not an uncaught error),
/// e.g. a plugin call that threw or timed out. [source] names where it
/// happened, such as `notifications.schedule`.
///
/// Only technical details belong here: callers pass the error itself, never
/// plan or log content.
void logError(String source, Object error, [StackTrace? stack]) {
  if (kDebugMode) debugPrint('[$source] $error');
  unawaited(_log?.record(error, stack, source: source));
}

/// Thrown into the log when a call did not answer in time.
class CallTimeout implements Exception {
  const CallTimeout(this.call, this.after);

  final String call;
  final Duration after;

  @override
  String toString() => 'CallTimeout: $call did not answer within $after';
}

/// Waits for [future] at most [timeout]. A failure or a timeout is logged
/// under [source] and [fallback] is returned instead, so callers always get
/// an answer.
Future<T> guarded<T>(
  String source,
  Future<T> future, {
  required Duration timeout,
  required T fallback,
}) async {
  try {
    return await future.timeout(timeout);
  } on TimeoutException {
    logError(source, CallTimeout(source, timeout), StackTrace.current);
    return fallback;
  } on Object catch (e, s) {
    logError(source, e, s);
    return fallback;
  }
}
