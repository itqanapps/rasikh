import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/app_info.dart' as app_info;
import 'diagnostics/text_store.dart';
import 'notifications.dart';
import 'reminder_schedule.dart';

/// Remembers which reminders were last scheduled, so the app can notice
/// when the system dropped them (a force stop, or an OEM battery manager
/// acting like one, cancels every alarm of the app).
class ReminderWatch {
  ReminderWatch(this._store, {this.release = app_info.appRelease});

  final TextStore _store;

  /// The app release that scheduled the reminders; after an update the
  /// earlier record is not trusted.
  final String release;

  /// Reminders this close to their time may be firing; they are not
  /// expected any more.
  static const margin = Duration(minutes: 2);

  Future<void> _queue = Future.value();

  /// Runs [action] after any earlier one has finished.
  Future<T> serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Ids of the reminders recorded by [remember] that are still to come
  /// after [now]; empty when the record is from another release or other
  /// reminder [settings], or there is none.
  Future<List<int>> expected({
    required String settings,
    required DateTime now,
  }) async {
    try {
      final text = await _store.read();
      if (text == null || text.isEmpty) return const [];
      final json = jsonDecode(text) as Map<String, Object?>;
      if (json['release'] != release || json['settings'] != settings) {
        return const [];
      }
      final after = now.add(margin);
      return [
        for (final r in json['reminders']! as List)
          if (DateTime.parse((r as Map)['at'] as String).isAfter(after))
            r['id'] as int,
      ];
    } on Object {
      return const [];
    }
  }

  /// Records the reminders of [schedule] that are after [now].
  Future<void> remember(
    ReminderSchedule schedule, {
    required String settings,
    required DateTime now,
  }) => _store.write(
    jsonEncode({
      'release': release,
      'settings': settings,
      'reminders': [
        for (final r in schedule.reminders)
          if (r.at.isAfter(now))
            {'id': r.id, 'at': r.at.toUtc().toIso8601String()},
      ],
    }),
  );

  /// Drops the record (e.g. when scheduling failed and the state is
  /// unknown).
  Future<void> forget() => _store.write('');
}

/// The reminder watch. Overridden in `main` with one stored in a file.
final reminderWatchProvider = Provider<ReminderWatch>(
  (ref) => ReminderWatch(MemoryTextStore()),
);

/// Checks whether the reminders scheduled last time were wiped (calls
/// [onWiped] with how many were expected), then applies [schedule] and
/// records it. Runs one sync at a time. Returns whether applying worked.
Future<bool> syncReminders({
  required ReminderService service,
  required ReminderWatch watch,
  required ReminderSchedule schedule,
  required String settings,
  required DateTime now,
  required Future<void> Function(int expected) onWiped,
}) => watch.serial(() async {
  final expected = await watch.expected(settings: settings, now: now);
  if (expected.isNotEmpty) {
    final armed = await service.armed(expected);
    if (armed != null && armed.isEmpty) await onWiped(expected.length);
  }
  final ok = await service.apply(schedule);
  if (ok) {
    await watch.remember(schedule, settings: settings, now: now);
  } else {
    await watch.forget();
  }
  return ok;
});

/// Recorded in the error log when scheduled reminders were found wiped.
class RemindersWiped implements Exception {
  const RemindersWiped(this.expected);

  /// How many future reminders had been scheduled.
  final int expected;

  @override
  String toString() =>
      'RemindersWiped: none of $expected scheduled reminders is set';
}
