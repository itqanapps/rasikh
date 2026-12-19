import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/services/diagnostics/error_log.dart';
import 'package:rasikh/services/diagnostics/log_error.dart';
import 'package:rasikh/services/diagnostics/text_store.dart';

/// Sends handled errors to a fresh in-memory log for this test.
ErrorLog attachMemoryLog() {
  final log = ErrorLog(MemoryTextStore());
  attachErrorLog(log);
  addTearDown(() => attachErrorLog(null));
  return log;
}
