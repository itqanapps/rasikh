import 'package:flutter/foundation.dart';

import 'error_log.dart';

/// Records uncaught errors in [log]: framework errors (build, layout,
/// paint) and errors that reach the root zone, such as failed futures.
/// Errors are still reported as before (console in debug builds).
void captureErrors(ErrorLog log) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    log.record(details.exception, details.stack, source: 'flutter');
    previous?.call(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.record(error, stack, source: 'platform');
    // Not handled here: let the engine report it as usual.
    return false;
  };
}
