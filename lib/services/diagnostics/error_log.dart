import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_info.dart' as app_info;
import 'text_store.dart';

/// One recorded error. Holds only technical details: the error text, where
/// it happened, the app version and the system. No plans, events or ranges
/// are added.
class ErrorLogEntry {
  const ErrorLogEntry({
    required this.time,
    required this.error,
    this.stack,
    this.source,
    required this.appVersion,
    required this.os,
  });

  /// Longest kept error text, in characters.
  static const maxErrorLength = 2000;

  /// Longest kept stack trace, in characters.
  static const maxStackLength = 6000;

  factory ErrorLogEntry.fromJson(Map<String, Object?> json) => ErrorLogEntry(
    time: DateTime.parse(json['time']! as String),
    error: json['error']! as String,
    stack: json['stack'] as String?,
    source: json['source'] as String?,
    appVersion: json['appVersion'] as String? ?? 'unknown',
    os: json['os'] as String? ?? 'unknown',
  );

  final DateTime time;
  final String error;
  final String? stack;

  /// Where it was caught, e.g. «flutter», «platform», a handled failure such
  /// as «updates.install», or «android» for a native crash.
  final String? source;
  final String appVersion;
  final String os;

  /// Identifies the entry in the log (its time, source and text sizes), so
  /// entries sent with a report can be removed once it is delivered.
  String get key =>
      '${time.toUtc().toIso8601String()}|${source ?? ''}|'
      '${error.length}|${stack?.length ?? 0}';

  Map<String, Object?> toJson() => {
    'time': time.toUtc().toIso8601String(),
    'error': error,
    if (stack != null) 'stack': stack,
    if (source != null) 'source': source,
    'appVersion': appVersion,
    'os': os,
  };
}

/// A small rotating log of errors, kept on the device. It is never sent
/// automatically; the user can attach it to a problem report.
class ErrorLog {
  ErrorLog(
    this._store, {
    this.os = 'unknown',
    this.appVersion = app_info.appRelease,
    this.maxEntries = 50,
    this.maxBytes = 100 * 1024,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final TextStore _store;

  /// The system description stored with each entry.
  final String os;

  /// The app version stored with each entry.
  final String appVersion;

  /// Most entries kept; older ones are dropped first.
  final int maxEntries;

  /// Largest size of the stored log in bytes; older entries are dropped
  /// first.
  final int maxBytes;

  final DateTime Function() _now;

  /// Serializes reads and writes.
  Future<void> _queue = Future.value();

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Records [error] with its [stack]. Never throws: a failing log must not
  /// cause more errors. The same error repeated within a few seconds is
  /// recorded once.
  Future<void> record(Object error, StackTrace? stack, {String? source}) {
    final entry = ErrorLogEntry(
      time: _now(),
      error: _cut('$error', ErrorLogEntry.maxErrorLength),
      stack: stack == null || '$stack'.isEmpty
          ? null
          : _cut('$stack', ErrorLogEntry.maxStackLength),
      source: source,
      appVersion: appVersion,
      os: os,
    );
    return _locked(() async {
      final entries = await _read();
      if (entries.isNotEmpty) {
        final last = entries.last;
        if (last.error == entry.error &&
            last.stack == entry.stack &&
            entry.time.difference(last.time).inSeconds.abs() < 5) {
          return;
        }
      }
      await _write(rotate([...entries, entry], maxEntries, maxBytes));
    }).catchError((Object _) {});
  }

  /// The stored entries, oldest first.
  Future<List<ErrorLogEntry>> entries() => _locked(_read);

  /// Removes all entries.
  Future<void> clear() => _locked(() => _store.write(''));

  /// Removes the entries whose [ErrorLogEntry.key] is in [keys]; entries
  /// recorded since stay. Never throws.
  Future<void> remove(Iterable<String> keys) {
    final drop = keys.toSet();
    if (drop.isEmpty) return Future.value();
    return _locked(() async {
      final entries = await _read();
      final kept = [
        for (final e in entries)
          if (!drop.contains(e.key)) e,
      ];
      if (kept.length != entries.length) await _write(kept);
    }).catchError((Object _) {});
  }

  Future<List<ErrorLogEntry>> _read() async {
    final text = await _store.read();
    if (text == null) return [];
    return [
      for (final line in const LineSplitter().convert(text))
        if (line.trim().isNotEmpty) ?_parse(line),
    ];
  }

  static ErrorLogEntry? _parse(String line) {
    try {
      return ErrorLogEntry.fromJson(jsonDecode(line) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> _write(List<ErrorLogEntry> entries) =>
      _store.write(entries.map((e) => '${jsonEncode(e.toJson())}\n').join());

  /// Keeps the newest entries so that there are at most [maxEntries] and
  /// their stored form is at most [maxBytes] long.
  static List<ErrorLogEntry> rotate(
    List<ErrorLogEntry> entries,
    int maxEntries,
    int maxBytes,
  ) {
    final kept = <ErrorLogEntry>[];
    var size = 0;
    for (final entry in entries.reversed) {
      if (kept.length >= maxEntries) break;
      final bytes = utf8.encode(jsonEncode(entry.toJson())).length + 1;
      if (size + bytes > maxBytes) break;
      size += bytes;
      kept.add(entry);
    }
    return kept.reversed.toList();
  }

  static String _cut(String text, int max) =>
      text.length <= max ? text : '${text.substring(0, max)}…';
}

/// The error log. Overridden in `main` with one stored in a file.
final errorLogProvider = Provider<ErrorLog>(
  (ref) => ErrorLog(MemoryTextStore()),
);
